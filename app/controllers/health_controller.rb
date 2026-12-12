# frozen_string_literal: true

# Health check with build provenance (GET /up, also /up.json).
#
# Replaces Rails' bare `rails/health#show`, which only answers "up" — that
# tells you the container runs, not *which* build runs. The monitoring app
# compares `revision` with the newest commit on GitHub.
#
# Deliberately sparse: the endpoint is public, so it carries the commit and
# nothing else. No environment names, no paths, no versions, no dependency
# status. Same shape in every app (see sharewise_news / beancounter_ng).
class HealthController < ActionController::API
  def show
    render json: {
      status: "ok",
      # Set as build args in CI. "unknown" means a local build or an image
      # predating this change.
      revision: ENV.fetch("GIT_SHA", "unknown"),
      ref: ENV.fetch("GIT_REF", "unknown"),
      built_at: ENV.fetch("BUILT_AT", "unknown")
    }
  end
end
