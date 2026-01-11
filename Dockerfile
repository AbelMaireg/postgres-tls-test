FROM oven/bun:canary-alpine

COPY package.json bun.lock ./
COPY . ./

RUN bun install
CMD ["bun", "run", "index.ts"]
