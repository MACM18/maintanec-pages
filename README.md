# MACM infrastructure error pages

This is the static fallback service used by the Traefik/Dokploy global error
middleware. It serves the branded error pages for upstream failures and
returns a real HTTP 404 for unknown fallback requests.

## Runtime behavior

- `/` and `/index.html` return `404`; the bundled index is not a public
  homepage.
- Unknown paths and query-string probes return `404` with the custom page.
- `/css/style.css` remains available to the error pages.
- `/403.html`, `/404.html`, `/500.html`, `/502.html`, `/503.html`, and
  `/504.html` remain
  directly fetchable so Traefik's `errors` middleware can retrieve them.
- Hidden files and directories are rejected, including `/.env` and
  `/.git/config`.
- `/healthz` returns `200 OK` for container health checks.

The Traefik middleware should continue to request pages using a path such as
`/{status}.html`, for example `/404.html`.

## Local verification

Build and run the image:

```bash
docker build -t macm-error-pages:test .
docker run --rm --name macm-error-pages-test -p 8080:80 macm-error-pages:test
```

In another terminal, verify the important responses:

```bash
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/
curl -sS -o /dev/null -w '%{http_code}\n' 'http://127.0.0.1:8080/?url=.env'
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/.env
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/css/style.css
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/404.html
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/504.html
curl -sS -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8080/healthz
```

Expected status codes are `404`, `404`, `404`, `200`, `200`, `200`, and `200`.

## Design

- Light-themed error pages with `#FEFCFB` background.
- Subtle CSS animations and floating HTTP status codes.
- Mobile-responsive layout with consistent MACM branding.
