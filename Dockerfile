### Multi-stage Dockerfile for building and serving the Vite React app
FROM node:20-alpine AS builder
WORKDIR /app
COPY package.json package-lock.json* ./
COPY public ./public
COPY src ./src
COPY index.html vite.config.js ./

RUN npm ci --silent
RUN npm run build

FROM nginx:stable-alpine
COPY --from=builder /app/dist /usr/share/nginx/html
# Remove default nginx conf and use a simple config allowing SPA routing
RUN rm /etc/nginx/conf.d/default.conf
COPY nginx.conf /etc/nginx/conf.d
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
