#!/bin/bash
# Chooses the certificate every https endpoint of the app serves and the apps trust, then runs the app.
# The host's development certificate, exported to certificate/ next to compose.yaml, comes first: the host's browser
# and agents trust it. Without it the app serves the certificate the image made, which nothing outside trusts.
host=/etc/mcp-sample/certificate
image=/etc/mcp-sample/image-certificate

if [ -r "$host/localhost.crt" ] && [ -r "$host/localhost.key" ]; then
  folder=$host
  echo "Serving the host's development certificate from certificate/"
elif [ -e "$host/localhost.crt" ] || [ -e "$host/localhost.key" ]; then
  echo 'certificate/ next to compose.yaml holds only part of the certificate, or the apps cannot read it; from that folder run:
  dotnet dev-certs https --export-path certificate/localhost.crt --format PEM --no-password
  (on Linux and macOS add: chmod a+r certificate/*)'
  exit 1
else
  folder=$image
  echo "Serving the image's own certificate, which browsers and agents do not trust: no certificate/localhost.crt next to compose.yaml"
fi

export Kestrel__Certificates__Default__Path=$folder/localhost.crt
export Kestrel__Certificates__Default__KeyPath=$folder/localhost.key
# .NET on Linux trusts the roots in SSL_CERT_FILE, the public ones the image sets, and in this folder
export SSL_CERT_DIR=$folder
exec "$@"
