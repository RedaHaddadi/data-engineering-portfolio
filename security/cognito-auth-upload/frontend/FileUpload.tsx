import { useContext, useEffect, useState } from "react";
import Dropzone from "../../../components/Dropzone/Dropzone";
import { allowedCountryIds } from "../../../libs/config";
import { AuthContext } from "../../../contexts/authContext";
import { apiConfig } from "../../../libs/config";

function FileUpload() {
  const auth = useContext(AuthContext);
  const [countryId, setCountryId] = useState<string | null>("");
  const [role, setRole] = useState("");
  const [userCountries, setUserCountries] = useState<string[]>([]);
  const [isLoading, setIsLoading] = useState(true);

  useEffect(() => {
    const fetchAttributes = async () => {
      setIsLoading(true);
      try {
        const attrs = await auth.getAttributes();
        const userRole = attrs["custom:role"];
        setRole(userRole);

        if (userRole === "admin") {
          setUserCountries([]);
          setCountryId(allowedCountryIds[0]);
        } else {
          const countries = (attrs["custom:country"] || "")
            .split(",")
            .map((c: string) => c.trim());
          setUserCountries(countries);
          if (countries.length > 0) setCountryId(countries[0]);
        }
      } catch (e) {
        console.error(e);
      }
      setIsLoading(false);
    };
    fetchAttributes();
  }, [auth]);

  const isAdmin = role === "admin";
  const countryOptions = isAdmin
    ? allowedCountryIds.map((id) => ({ value: id, label: id }))
    : userCountries.map((id) => ({ value: id, label: id }));

  const handleSubmission = async (selectedFile: File) => {
    const session = await auth.getSession();
    const token = session.tokens.idToken.toString();

    // NOTE: email is NOT in the URL anymore — it's extracted server-side
    // from the JWT token validated by the Cognito Authorizer.
    const apiUrl =
      `${import.meta.env.VITE_API_UPLOAD_URL}/upload` +
      `?filename=${selectedFile.name}&country=${countryId}`;

    const response = await fetch(apiUrl, {
      method: "POST",
      headers: {
        "Content-Type": "text/plain",
        Authorization: `Bearer ${token}`,
        "x-api-key": apiConfig.apiKey,
      },
      body: selectedFile,
    });

    if (response.status === 200) return selectedFile;
    if (response.status === 401) {
      throw new Error(
        `Unauthorized to upload for country: ${countryId}`
      );
    }
    throw new Error((await response.text()) || "Upload failed");
  };

  if (isLoading) return <div>Loading...</div>;

  if (!countryId) return <div>No country assigned</div>;

  return (
    <div>
      <h2>File Upload — {countryId}</h2>

      {(isAdmin || userCountries.length > 1) && (
        <select
          value={countryId}
          onChange={(e) => setCountryId(e.target.value)}
        >
          {countryOptions.map((opt) => (
            <option key={opt.value} value={opt.value}>
              {opt.label}
            </option>
          ))}
        </select>
      )}

      <p>
        Format: <code>{`{country}_platform_upload_{ddmmyyyy}_{id}.csv`}</code>
      </p>

      <Dropzone
        onUploadFile={handleSubmission}
        fileNamePatterns={[
          new RegExp(
            `${countryId.toLowerCase()}_platform_upload_\\d{8}_.*\\.csv`
          ),
        ]}
      />
    </div>
  );
}

export default FileUpload;
