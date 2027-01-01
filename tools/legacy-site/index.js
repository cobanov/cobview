// Local browser libraries belong to the origin that created them. Serve the
// current viewer at its original path so people can still open their recents.
export default {
  async fetch(request, env) {
    const url = new URL(request.url)
    url.protocol = 'https:'
    url.host = 'cobview.cobanov.dev'
    if (url.pathname === '/app' || url.pathname.startsWith('/app/')) {
      if (request.method !== 'GET' && request.method !== 'HEAD') {
        return new Response(null, { status: 405, headers: { Allow: 'GET, HEAD' } })
      }
      const response = await env.COBVIEW.fetch(new Request(url, request))
      if (response.status >= 300 && response.status < 400 && response.headers.has('Location')) {
        const target = new URL(response.headers.get('Location'), url)
        target.host = 'orbit.cobanov.dev'
        return Response.redirect(target.href, response.status)
      }
      return response
    }
    return Response.redirect(url.href, 308)
  }
}
