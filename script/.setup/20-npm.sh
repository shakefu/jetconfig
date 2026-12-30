# script/.setup/20-npm.sh — install locked npm dependencies.
# requires: npm
20-npm() {
  info "installing npm dependencies (npm ci)"
  npm ci
}
