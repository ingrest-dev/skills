# Certificates

> Ingrest docs. Online: https://ingrest.com/docs/sites/certificates/

Certificates live in **Certificates**. A site can issue its own certificate right in the wizard, while a certificate for
several domains or a wildcard is created here and then picked in the site settings.

## Sources

- **ACME.** The CA is chosen per certificate: Let's Encrypt (default), ZeroSSL, Google Trust Services (these need EAB
  keys) or your own ACME server. The default CA and EAB keys are set in the ACME settings; accounts show in the
  **Certificate authorities** tab.
- **Upload own.** The panel does not renew such a certificate.
- **Self-signed.** For a year, renews itself, can include IP addresses.

## Domain validation

- **HTTP-01** is the default. The domain must point at the server and port 80 must be open. If the firewall blocks
  countries or lists, or the web server port's sources are limited, port 80 opens to everyone for the check, at most 10 minutes.
- **DNS-01** is needed for wildcards (`*.example.com`) and when port 80 is closed. Add DNS access in the **DNS
  providers** tab: about twenty providers are supported, such as Cloudflare, Hetzner, DigitalOcean, OVH, Amazon Route 53
  and PowerDNS, plus RFC 2136 and an HTTP request to your own service.

## Defaults

- EC P-256 key; P-384, RSA 2048 and RSA 4096 are available.
- Renewal: when the CA suggests a time (ACME Renewal Info), or at two thirds of the validity.
- An alert 14 days before expiry.
- The site TLS profile is intermediate (TLS 1.2 and up); modern keeps only TLS 1.3.

## Limits

- The panel renews certificates. While it is stopped, sites work but certificates are not renewed.
