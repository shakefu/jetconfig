# script/.setup/20-npm.sh — install locked npm dependencies.
# requires: mise
20-npm() {
  info "installing npm dependencies (npm ci)"
  mise exec -- npm ci
}
