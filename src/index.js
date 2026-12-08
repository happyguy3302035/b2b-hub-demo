const SITEMAP_XML = `<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>https://hub.primelayerai.uk/</loc>
    <changefreq>weekly</changefreq>
    <priority>1.0</priority>
  </url>
</urlset>`;

const SECURITY_HEADERS = {
  "Strict-Transport-Security": "max-age=31536000; includeSubDomains; preload",
  "X-Content-Type-Options": "nosniff",
  "X-Frame-Options": "SAMEORIGIN",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Content-Security-Policy": [
    "default-src 'self'",
    "script-src 'self' 'unsafe-inline' https://www.googletagmanager.com https://www.googleadservices.com https://snap.licdn.com https://connect.facebook.net",
    "style-src 'self' 'unsafe-inline' https://fonts.googleapis.com",
    "font-src 'self' https://fonts.gstatic.com data:",
    "img-src 'self' https: data:",
    "frame-src 'self' https://www.youtube.com https://www.youtube-nocookie.com",
    "connect-src 'self' https://www.google-analytics.com https://region1.google-analytics.com https://px.ads.linkedin.com",
    "frame-ancestors 'self'",
    "base-uri 'self'",
    "form-action 'self'"
  ].join("; ")
};

function applySecurityHeaders(response, extraHeaders = {}) {
  const headers = new Headers(response.headers);

  for (const [key, value] of Object.entries(SECURITY_HEADERS)) {
    headers.set(key, value);
  }

  for (const [key, value] of Object.entries(extraHeaders)) {
    headers.set(key, value);
  }

  return new Response(response.body, {
    status: response.status,
    statusText: response.statusText,
    headers
  });
}

export default {
  async fetch(request, env, ctx) {
    const url = new URL(request.url);
    if (url.protocol === "http:") {
      url.protocol = "https:";
      return Response.redirect(url.toString(), 301);
    }
    // 1. 回應 /sitemap.xml
    if (url.pathname === "/sitemap.xml") {
      if (request.method !== "GET" && request.method !== "HEAD") {
        return applySecurityHeaders(
          new Response("Method Not Allowed", { status: 405 }),
          { Allow: "GET, HEAD" }
        );
      }

      const xmlBody = request.method === "HEAD" ? null : SITEMAP_XML;
      return applySecurityHeaders(
        new Response(xmlBody, { status: 200 }),
        {
          "Content-Type": "application/xml; charset=utf-8",
          "Cache-Control": "public, max-age=3600"
        }
      );
    }

    // 2. 其他路徑：若綁定 Static Assets（env.ASSETS）則先取靜態檔，否則交由 fetch(request)
    let originResponse;
    if (env && env.ASSETS && typeof env.ASSETS.fetch === "function") {
      originResponse = await env.ASSETS.fetch(request);
    } else {
      originResponse = await fetch(request);
    }

    return applySecurityHeaders(originResponse);
  }
};