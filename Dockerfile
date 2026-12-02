# Stage 1: Build the application
FROM node:24-alpine AS builder

WORKDIR /app

# Install the required package manager
RUN npm install --global pnpm@12.6.0

# Copy package files
COPY app/it-tools/package.json app/it-tools/pnpm-lock.yaml app/it-tools/pnpm-workspace.yaml ./

# Copy patch files needed by pnpm
COPY app/it-tools/patches/ ./patches/

# Copy stub files needed by pnpm
COPY app/it-tools/stubs/ ./stubs/

# Install dependencies
RUN pnpm install --frozen-lockfile

# Copy the application source code
COPY app/it-tools/ ./

# Build the production application
RUN pnpm build


# Stage 2: Production environment
FROM nginx:alpine

# Copy production files from the builder stage
COPY --from=builder /app/dist /usr/share/nginx/html