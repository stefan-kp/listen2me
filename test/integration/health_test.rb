# frozen_string_literal: true

require "test_helper"

class HealthTest < ActionDispatch::IntegrationTest
  test "GET /up answers with the build provenance from the image's ENV" do
    env = { "GIT_SHA" => "abc1234", "GIT_REF" => "main", "BUILT_AT" => "2026-12-12T12:00:00Z" }
    with_env(env) { get "/up" }

    assert_response :ok
    assert_equal(
      { "status" => "ok", "revision" => "abc1234", "ref" => "main", "built_at" => "2026-12-12T12:00:00Z" },
      response.parsed_body
    )
  end

  test "GET /up.json reports unknown provenance on a local build" do
    with_env("GIT_SHA" => nil, "GIT_REF" => nil, "BUILT_AT" => nil) { get "/up.json" }

    assert_response :ok
    assert_equal "ok", response.parsed_body["status"]
    assert_equal "unknown", response.parsed_body["revision"]
  end

  private

  def with_env(values)
    saved = values.keys.to_h { |key| [ key, ENV[key] ] }
    values.each { |key, value| ENV[key] = value }
    yield
  ensure
    saved.each { |key, value| ENV[key] = value }
  end
end
