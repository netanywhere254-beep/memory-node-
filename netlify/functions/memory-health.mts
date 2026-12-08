import { timingSafeEqual } from "node:crypto"
import type { Config } from "@netlify/functions"

function secretMatches(provided: string | null, expected: string): boolean {
  if (!provided) return false
  const left = Buffer.from(provided)
  const right = Buffer.from(expected)
  return left.length === right.length && timingSafeEqual(left, right)
}

export default async (request: Request): Promise<Response> => {
  if (request.method !== "GET") {
    return Response.json({ error: "method_not_allowed" }, { status: 405, headers: { Allow: "GET" } })
  }

  const gatewayToken = Netlify.env.get("MEMORY_GATEWAY_TOKEN")
  const memoryNodeUrl = Netlify.env.get("MEMORY_NODE_BASE_URL")
  const hindsightApiKey = Netlify.env.get("HINDSIGHT_API_KEY")
  const accessClientId = Netlify.env.get("CF_ACCESS_CLIENT_ID")
  const accessClientSecret = Netlify.env.get("CF_ACCESS_CLIENT_SECRET")

  if (!gatewayToken || !memoryNodeUrl || !hindsightApiKey || !accessClientId || !accessClientSecret) {
    return Response.json({ error: "gateway_not_configured" }, { status: 503 })
  }

  const authorization = request.headers.get("authorization")
  const suppliedToken = authorization?.startsWith("Bearer ") ? authorization.slice(7) : null
  if (!secretMatches(suppliedToken, gatewayToken)) {
    return Response.json({ error: "unauthorized" }, { status: 401 })
  }

  let healthUrl: URL
  try {
    const base = new URL(memoryNodeUrl)
    if (base.protocol !== "https:" || base.username || base.password || base.search || base.hash) {
      throw new Error("Invalid upstream URL")
    }
    healthUrl = new URL("/health", base)
  } catch {
    return Response.json({ error: "gateway_configuration_invalid" }, { status: 503 })
  }

  try {
    const upstream = await fetch(healthUrl, {
      method: "GET",
      headers: {
        Authorization: `Bearer ${hindsightApiKey}`,
        "CF-Access-Client-Id": accessClientId,
        "CF-Access-Client-Secret": accessClientSecret,
        Accept: "application/json"
      },
      signal: AbortSignal.timeout(6000),
      redirect: "error"
    })

    if (!upstream.ok) {
      return Response.json({ status: "unavailable", dependency_status: upstream.status }, { status: 502 })
    }

    return Response.json({ status: "ok", service: "memory-node", checked_at: new Date().toISOString() }, {
      status: 200,
      headers: { "Cache-Control": "no-store" }
    })
  } catch {
    return Response.json({ status: "unavailable" }, { status: 502, headers: { "Cache-Control": "no-store" } })
  }
}

export const config: Config = {
  path: "/api/memory/health",
  method: "GET",
  rateLimit: { action: "rate_limit", aggregateBy: "ip", windowSize: 60, windowLimit: 30 }
}
