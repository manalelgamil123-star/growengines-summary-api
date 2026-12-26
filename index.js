// Cloudflare Worker: the public front door of Mini GrowEngines.
// It checks a secret key and forwards valid requests to the Railway API.
//
// Settings (Worker > Settings > Variables and Secrets):
//   GATEWAY_KEY  (Secret)  the key callers must send in the x-api-key header
//   API_URL      (Text)    base URL of the Railway API, without a trailing slash

export default {
  async fetch(request, env) {
    // Read the key sent by the caller
    const key = request.headers.get("x-api-key");

    // Wrong or missing key: reject the request
    if (key !== env.GATEWAY_KEY) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { "Content-Type": "application/json" },
      });
    }

    // Correct key: forward the request to the Railway API
    const url = new URL(request.url);
    return fetch(env.API_URL + url.pathname + url.search);
  },
};
