require "test_helper"

# The unauthenticated Active Storage direct upload endpoint must stay closed.
class DirectUploadsClosedTest < ActionDispatch::IntegrationTest
  BLOB = { filename: "a.png", byte_size: 10, checksum: "eA2QVcFGeWYyp5ZfbVWddA==", content_type: "image/png" }.freeze

  test "an anonymous direct upload creates no blob" do
    assert_no_difference -> { ActiveStorage::Blob.count } do
      post rails_direct_uploads_path, params: { blob: BLOB }, as: :json
    end
    assert_response :not_found
  end
end
