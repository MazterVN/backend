defmodule StudentApp.Resources.Calculations.ProfileS3Path do
  use Ash.Resource.Calculation
  # @placeholder_image Application.compile_env!(:sms, :placeholder_image)
  def load(_query, _opts, _context) do
    [:profile]
  end

  def calculate(records, _, _context) do
    Enum.map(records, &get_profile_url/1)
  end

  defp get_profile_url(%{profile: profile}) do
    convert_to_s3_path(profile)
  end

  defp convert_to_s3_path(url) do
    # Parse the URL
    %URI{path: path} = URI.parse(url)

    # Split the path into segments
    [_slash, bucket, rest_of_path] = String.split(path, "/", parts: 3)

    # URL decode the path (to handle special characters)
    decoded_path = URI.decode(rest_of_path)

    # Return the bucket name and the S3 path
    {bucket, decoded_path}

    "s3://#{bucket}/#{decoded_path}"
  end
end
