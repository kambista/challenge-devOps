# Kambista DevOps Challenge

👋 Somos **Kambista** y estamos en la búsqueda de un nuevo miembro para nuestro equipo de tech que nos ayude a seguir ofreciendo la mejor experiencia de cambio. Para esto hemos preparado un reto técnico que consiste en **contenerizar, desplegar y diagnosticar** una API.

Te entregamos la API ya programada: no tienes que modificar su código.

## 📂 Estructura del repositorio

| Ruta | Contenido |
| --- | --- |
| `src/` | API de reportes |
| `test/` | Pruebas de la API |
| `api-application/` | Colección de Bruno para probar los endpoints |
| `.dist.env` | Ejemplo de variables de entorno |
| Rama `broken-deployment` | Manifiestos para la parte de troubleshooting |

## 🧰 Herramientas a usar

| Para | Herramienta |
| --- | --- |
| Aplicación | Node.js 24 · Express · MongoDB |
| Contenedores | Docker |
| Orquestación | Kubernetes (kind o Minikube) |
| CI/CD | GitHub Actions · Skaffold |
| Automatización | Bash |
| Nube (bonus) | GCP: Artifact Registry, GKE y Cloud Storage |
| Observabilidad (bonus) | Datadog; como alternativa, Prometheus y Grafana |

## ▶️ Cómo ejecutar la API

Necesitas una instancia de MongoDB (un contenedor o MongoDB Atlas).

```bash
npm ci
cp .dist.env .env
npm start
```

Para las pruebas y el lint:

```bash
npm test
npm run lint
```

## 🌐 API

| Endpoint | Qué hace |
| --- | --- |
| `GET /health` | Indica que el proceso está vivo |
| `GET /ready` | Indica que la conexión con MongoDB funciona |
| `POST /reports` | Genera un reporte y lo guarda en disco local o en Cloud Storage |

Ejemplo de body para `POST /reports`:

```json
{
  "title": "Reporte de prueba",
  "description": "Ejemplo de reporte"
}
```

## ⚙️ Variables de entorno

| Variable | Uso |
| --- | --- |
| `PORT` | Puerto de la API |
| `MONGODB_URI` | Conexión a MongoDB |
| `APP_ENV` | Nombre del ambiente |
| `REPORTS_BUCKET` | Bucket de Cloud Storage (opcional) |

## 🗺️ Dónde se ejecuta cada parte

La parte obligatoria no necesita una cuenta de nube. Algunos puntos del bonus sí, con tu propia cuenta y posibles costos.

MongoDB debe correr dentro del clúster, tanto en el local como en el del workflow; no necesitas MongoDB Atlas.

| Parte | Dónde |
| --- | --- |
| Docker, Kubernetes y troubleshooting | En tu máquina (kind o Minikube) |
| Workflow de despliegue | En GitHub Actions, sobre un clúster kind temporal |
| Imagen publicada | De preferencia Artifact Registry de GCP (bonus); si no tienes cuenta, GitHub Container Registry |
| Ambientes `qa` y `production` | Simulados dentro del workflow |

## 🚀 Requerimientos

1. **Docker:** crea la imagen de la API aplicando buenas prácticas y ejecútala localmente.
2. **Kubernetes:** Namespace, Deployment, Service y ConfigMap, preparados para mantener la API disponible y saludable.
3. **Workflow de despliegue reutilizable:** con `workflow_call`, recibe `service_name` y `environment` (`qa` o `production`) y falla si el ambiente no es válido.
4. **Disparadores:** QA se despliega con cada push a `feature/**` y `fix/**`; producción, con cada push a `main`. Ambos se pueden lanzar a mano.
5. **Etapas:** construir la imagen y publicarla de preferencia en Artifact Registry (o en GitHub Container Registry), generar y validar los manifiestos con Skaffold, desplegar en un clúster kind creado dentro del workflow y verificar el rollout.
6. **Versionado:** cada imagen publicada lleva una versión incremental (`v1`, `v2`, `v3`…). No se usa `latest`.
7. **Rollback:** explica o automatiza cómo volver a una versión anterior, en tu clúster local o redesplegando desde el workflow una versión ya publicada.
8. **Scripting:** al menos un script en Bash para automatizar una tarea del despliegue.
9. **Observabilidad:** explica cómo revisar logs, eventos y el estado de pods y deployments.

## 🚨 Troubleshooting

La rama `broken-deployment` tiene manifiestos con errores intencionales dentro de la carpeta `broken-deployment/`. Tráelos a tu rama:

```bash
git checkout origin/broken-deployment -- broken-deployment
```

Aplícalos con tu imagen en tu clúster local y corrígelos. **Se considera resuelto cuando todos los pods están listos y `GET /ready` responde 200 a través del Service.**

Sube los manifiestos corregidos a tu rama y, para cada error, documenta en **Mi solución**:

- El síntoma.
- Los comandos que usaste.
- La causa.
- La corrección.

## 📤 Instrucciones de entrega

1. Haz **fork** del repositorio [challenge-devOps](https://github.com/kambista/challenge-devOps). Desmarca la opción **Copy the main branch only** para que incluya todas las ramas.
2. Clona tu fork:

   ```bash
   git clone git@github.com:USERNAME/challenge-devOps.git
   ```

3. En tu fork, entra a la pestaña **Actions** y habilita los workflows.
4. Crea una rama con tu nombre:

   ```bash
   git checkout -b feature/nombre-apellido
   ```

5. Desarrolla tu solución y documenta en este `README.md`, en una sección **Mi solución**: arquitectura, cómo ejecutar y desplegar, problemas comunes y troubleshooting.
6. Realiza commits con mensajes semánticos.
7. Integra tu rama en el `main` de tu fork para demostrar el despliegue a producción.
8. Crea un **Pull Request** hacia `main` de `kambista/challenge-devOps`, incluye los enlaces a las ejecuciones de QA y producción y notifica a talentohumano@kambista.com.

Tienes **5 días calendario** para completar la prueba desde que la recibes. En la siguiente etapa se realizará una entrevista técnica para revisar la solución. Puedes usar documentación e IA, pero deberás explicar lo que entregues. Si no terminas algo, explica cómo lo harías.

## 🏆 Criterios de evaluación

- **Automatización:** despliegue claro, repetible y con versiones identificables.
- **Buenas prácticas:** en contenedores, Kubernetes y pipelines.
- **Diagnóstico:** capacidad para encontrar la causa de un problema y explicarla.
- **Mantenibilidad:** legibilidad, con una estructura de archivos clara y consistente.
- **Documentación:** otra persona puede reproducir tu solución.

## ⭐ Bonus (opcional)

No es obligatorio, pero **se valorará mucho** y puede marcar la diferencia en la selección. Preferimos pocos puntos y bien resueltos.

- ☁️ Publicar en Artifact Registry (preferido) y desplegar en GKE.
- 📊 Métricas, logs o alertas, de preferencia con Datadog; como alternativa, Prometheus y Grafana.
- 🔔 Notificar el resultado del despliegue en Slack.
- 🖥️ Ejecutar el pipeline en un runner self-hosted.
- 🗂️ Guardar los reportes en Cloud Storage.
- 🛡️ Ingress, HPA, NetworkPolicy o PodDisruptionBudget.
- 📝 Agregar en la documentación las decisiones técnicas relevantes.

---

Para cualquier duda o consulta, contacta a talentohumano@kambista.com.

¡Muchos éxitos! 🚀

## Mi solución

### Arquitectura

La API (Node.js 24 y Express) se empaqueta en una imagen Docker y se despliega en Kubernetes junto a MongoDB

![Arquitectura de la solución](docs/arquitectura.drawio.png)

| Ruta | Contenido |
| --- | --- |
| `Dockerfile`, `.dockerignore` | Imagen de la API |
| `k8s/base/` | Manifiestos comunes |
| `k8s/overlays/qa`, `k8s/overlays/production` | Diferencias por ambiente (namespace y `APP_ENV`) |
| `skaffold.yaml` | Build y despliegue con los perfiles `qa` y `production` |
| `broken-deployment/` | Manifiestos del reto ya corregidos |

### Requisitos

Docker, kind, kubectl y skaffold

### Desplegar con Docker

```bash
docker build -t reports-api:v0 .
docker network create kambista
docker run -d --name mongodb --network kambista mongo:8.0
docker run -d --name api --network kambista -p 3000:3000 \
  -e MONGODB_URI=mongodb://mongodb:27017/reports reports-api:v0

curl localhost:3000/ready
curl localhost:3000/health
curl -X POST localhost:3000/reports -H 'Content-Type: application/json' -d '{"title":"docker","description":"prueba local"}'

docker rm -f api mongodb && docker network rm kambista
```

Decisiones sobre la imagen:

- Base `node:24-alpine`: imagen ligera de node 24
- `npm ci --omit=dev && npm cache clean --force`: instalación sin dependencias de desarrollo y con limpieza de cache
- El proceso corre con el usuario `node`, no como root
- `CMD ["node", "src/server.js"]`: Node es PID 1, recibe `SIGTERM` y cierra ordenadamente
- `.dockerignore` evita enviar archivos innecesarios o sensibles al build

### Desplegar en Kubernetes

```bash
kind create cluster --name kambista

skaffold run -p qa -t v1
skaffold run -p production -t v1
```

Cada ambiente usa su propio namespace (`reports-qa` y `reports-production`), con su propia base de datos MongoDB

Probar el servicio:

```bash
kubectl port-forward -n reports-<qa|production> svc/reports-api 8080:80

# en otra terminal
curl -i localhost:8080/health
curl -i localhost:8080/ready
curl -i -X POST localhost:8080/reports \
  -H 'Content-Type: application/json' \
  -d '{"title":"prueba","description":"local"}'
```

### Troubleshooting de `broken-deployment`

Los errores descritos se encuentran corregidos en los manifiestos de la carpeta `broken-deployment`

#### Error 1: la imagen no se puede descargar

- **Síntoma:** pods desplegados con el error `ImagePullBackOff`
- **Comandos:** `kubectl describe pod <pod> -n devops-test`
- **Causa:** la imagen existía de manera local en Docker, pero no en el nodo de kind, así que Kubernetes intentó descargarla de Docker Hub
![Error 1](docs/Error1.png)
- **Corrección:** Cargar la imagen en el cluster de kind con el comando `kind load docker-image reports-api:v0 --name kambista`

#### Error 2: el contenedor se reinicia

- **Síntoma:** pods desplegados con el error `restarting failed container`
- **Comandos:** `kubectl logs <pod> -n devops-test`, muestra `Falta la variable de entorno MONGODB_URI`
- **Causa:** el ConfigMap definía `MONGO_URL`, pero la aplicación necesita `MONGODB_URI` para arrancar
![Error 2.1](docs/Error2.1.png)
![Error 2.2](docs/Error2.2.png)
- **Corrección:** renombrar la variable de entorno, aplicar el configmap y reiniciar los pods  `kubectl rollout restart deployment/reports-api -n devops-test`

#### Error 3: el pod nunca queda listo

- **Síntoma:** pod `Running` pero no `READY`, con `Readiness probe failed: statuscode: 404`
- **Comandos:** `kubectl describe pod <pod> -n devops-test`
- **Causa:** `readinessProbe` apuntaba a una ruta que no existe en la API
![Error 3](docs/Error3.png)
- **Corrección:** cambiar la ruta a `/ready`, aplicar el deployment y reiniciar los pods  `kubectl rollout restart deployment/reports-api -n devops-test`


#### Error 4: el Service no llega a la API

- **Síntoma:** `connection refused` al acceder a través del Service
- **Comandos:** `kubectl port-forward -n devops-test svc/reports-api 8080:80`
- **Causa:** el service definía `targetPort: 8080`, pero el contenedor escucha en el puerto 3000
![Error 4](docs/Error4.png)
- **Corrección:** cambiar `targetPort: 3000` en el service

#### Verificación y observabilidad

Resultado: se verifican los logs, eventos y estado. Todos los pods listos en estado `1/1 Running` y el endpoint `/ready` responde `HTTP 200 OK` a través del service

`kubectl get pods,deployments,svc -n devops-test`
![Valid 1](docs/valid1.png)

`kubectl run curl -n devops-test --rm -it --restart=Never --image=curlimages/curl -- curl -i http://reports-api/ready`
![Valid 2](docs/valid2.png)

`kubectl logs deployment/reports-api -n devops-test`
![Valid 3](docs/valid3.png)

`kubectl get events -n devops-test --sort-by=.lastTimestamp`
![Valid 4](docs/valid4.png)

### Pipeline y versionado

`cd.yaml` define los disparadores (`feature/**` y `fix/**` a QA, `main` a producción, o manual) y llama a `deploy.yaml`, que valida el ambiente, ejecuta lint y pruebas, publica la imagen en GHCR, genera y valida los manifiestos, despliega en kind y verifica los endpoints de la API con `scripts/smoke-test.sh`.

Cada imagen se etiqueta `v<run_number>`. La numeración es incremental y puede tener saltos si una ejecución falla.

### Rollback

Probado en el clúster local, en `reports-production`.

**1. Generar una nueva revisión.** Se agrega una variable de prueba (`DEMO=2`), lo que cambia el deployment y crea la revisión 2.

```bash
kubectl set env deployment/reports-api -n reports-production DEMO=2
kubectl rollout history deployment/reports-api -n reports-production
```

![Creación de la revisión 2](docs/rollback1.png)

**2. Volver a la versión anterior.**

```bash
kubectl rollout undo deployment/reports-api -n reports-production
kubectl rollout status deployment/reports-api -n reports-production
```

![Rollback aplicado](docs/rollback2.png)

La revisión 1 pasa a ser la 3 y la variable `DEMO` desaparece.

`rollout undo` es una medida de emergencia: no revierte el ConfigMap ni los datos de MongoDB, y no cambia el repositorio. Después se debe corregir en Git y volver a desplegar. El `Warning` de la captura se refiere justamente a esta diferencia entre el clúster y lo aplicado con `kubectl apply`.

El clúster del workflow es efímero, por lo que en CI la mejora es redesplegar una versión ya publicada en GHCR. Para volver a una versión publicada ejecutar manualmente el wrokflow `CD`, indicando el ambiente y la versión (vN). Se redespliega esa imagen sin reconstruirla, con los manifiestos de la rama elegida.
