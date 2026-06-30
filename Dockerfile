# Stage 1: Build the Vite frontend
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files first to leverage Docker layer caching
COPY package*.json ./

# Install all dependencies (including devDependencies for Vite)
RUN npm ci

# Copy the rest of the application files
COPY . .

# Build the Vite frontend (outputs to dist/)
RUN npm run build

# Stage 2: Serve the application
FROM node:16-alpine

WORKDIR /app

# Copy package files for production dependency installation
COPY package*.json ./

# Install only production dependencies to keep the image small
RUN npm ci --omit=dev && npm cache clean --force

# Copy the built static files from the builder stage
COPY --from=builder /app/dist ./dist

# Copy the backend entrypoint
COPY index.js ./

# Expose the API and UI port
EXPOSE 5000

# Start the express server
CMD ["node", "index.js"]
