# The Hugo toolchain, nothing else. This image does not serve the site — it
# builds it. Nginx Proxy Manager serves the output directly, so a second nginx
# inside a container was one hop of nothing.
#
# The site is mounted rather than COPYed, so editing content needs no rebuild:
# the image is a tool, not a package. Rebuild it only to move Hugo versions.
FROM alpine:latest

# git is for hugo.toml's enableGitInfo, which reads each content file's last
# commit date for its ISSUE DATE row. Hugo shells out to the real binary and
# fails the build rather than warning when it is absent.
RUN apk add --no-cache hugo git

WORKDIR /site

# Hugo's default destination is ./public relative to the working directory, and
# /site is the bind-mounted source — so the output lands straight in the host's
# public/ with no second mount. An explicit --destination onto its own mount
# fails: Docker creates a missing bind-mount source as root, and Hugo cannot then
# set timestamps on it as an unprivileged user.
# --cleanDestinationDir removes files the build no longer produces. Without it
# a renamed or fingerprinted asset leaves its predecessor behind in public/,
# still served, still stale — which is exactly the failure this repo just had.
CMD ["hugo", "--minify", "--cleanDestinationDir"]
