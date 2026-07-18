# GrokSearch-rs Docker image (fork packaging)
# Shape A: mcp-proxy (Streamable HTTP) + official grok-search-rs (stdio MCP)
# Aligns with Tower deployment: groksearch-official-mcp
#
# Default: install pinned npm packages (matches validated 0.1.17 runtime).
# Override build-args to pin newer releases.

ARG NODE_VERSION=22-bookworm-slim
ARG GROK_SEARCH_RS_VERSION=0.1.17
ARG MCP_PROXY_VERSION=6.5.4

FROM node:${NODE_VERSION}

ARG GROK_SEARCH_RS_VERSION
ARG MCP_PROXY_VERSION

LABEL org.opencontainers.image.title="groksearch-rs" \
      org.opencontainers.image.description="Official grok-search-rs stdio MCP behind mcp-proxy (Streamable HTTP)" \
      org.opencontainers.image.source="https://github.com/yefeng8771/GrokSearch-rs" \
      org.opencontainers.image.licenses="MIT"

RUN npm install --global --omit=dev \
      "grok-search-rs@${GROK_SEARCH_RS_VERSION}" \
      "mcp-proxy@${MCP_PROXY_VERSION}" \
    && npm cache clean --force

ENV MCP_PROXY_HOST=0.0.0.0 \
    MCP_PROXY_PORT=8000 \
    NODE_ENV=production

EXPOSE 8000

# mcp-proxy exposes Streamable HTTP MCP (typically /mcp).
# grok-search-rs runs as stdio child and reads GROK_SEARCH_* / TAVILY_* / FIRECRAWL_* env.
CMD ["sh", "-c", "exec mcp-proxy --host \"${MCP_PROXY_HOST}\" --port \"${MCP_PROXY_PORT}\" -- grok-search-rs"]
