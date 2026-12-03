require "test_helper"

# The unauthenticated Active Storage direct upload endpoint must stay closed.
class DirectUploadsClosedTest < ActionDispatch::IntegrationTest
  BLOB = { filename: "a.png", byte_size: 10, checksum: "eA2QVcFGeWYyp5ZfbVWddA==", content_type: "image/png" }.freeze

  # listen2me has no Active Storage tables, so the 404 is all there is to check.
  test "an anonymous direct upload answers 404" do
    post rails_direct_uploads_path, params: { blob: BLOB }, as: :json
    assert_response :not_found
  end
end
