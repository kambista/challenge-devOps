# IMAGEN base ligera
FROM node:24-alpine

# Directorio de trabajo
WORKDIR /app

# Copiar e instalar las dependencias
COPY --chown=node:node package.json package-lock.json ./
RUN npm ci --omit=dev \
    && npm cache clean --force

# Copiar el código
COPY --chown=node:node src ./src

# Usuario node para ejecutar la aplicación
USER node

#Exponer el puerto
EXPOSE 3000

# Comando de inicio
CMD ["node", "src/server.js"]