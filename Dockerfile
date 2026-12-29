FROM node:24-alpine
WORKDIR /app
ENV NODE_ENV=production \
    PORT=3000
COPY package*.json ./
# omitir instalación de devDependencies y limpiar cache
RUN npm ci --omit=dev && npm cache clean --force
COPY src/ ./src/
# ejecutar proceso como user node y no root
USER node
EXPOSE ${PORT}
# ejecutar node directamente para que sea PID 1 y reciba SIGTERM
CMD ["node", "src/server.js"]
