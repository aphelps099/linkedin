FROM node:22-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends espeak-ng ca-certificates fonts-liberation && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY package.json package-lock.json ./
# This service uses CPU inference; avoid downloading unused CUDA binaries.
RUN npm ci --onnxruntime-node-install-cuda=skip
COPY . .
# Cache the model in the image and exercise both Linux voices before deployment.
RUN npm run build && node scripts/check-post-beat-service.mjs && npm prune --omit=dev --onnxruntime-node-install-cuda=skip && node scripts/warm-beat-voices.mjs
ENV NODE_ENV=production
ENV POST_BEAT_CACHE_DIR=/data/linkedin-beat-cache
ENV OMP_NUM_THREADS=2
EXPOSE 8080
CMD ["npm", "start"]
