# Kambista DevOps Challenge

[Mi solución](#mi-solución) · [Evidencias](#guía-de-revisión) · [Arranque local](#entorno-local-con-docker-compose) · [Troubleshooting](#diagnóstico-de-broken-deployment)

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

La API original arranca con dos réplicas y usa MongoDB dentro de Kubernetes. GitHub Actions publica la imagen en GHCR y crea un clúster kind para cada despliegue. **QA y producción son simulaciones**. Al terminar se elimina el clúster y queda la imagen versionada para reproducir el despliegue o hacer rollback.

### Arquitectura del pipeline

```mermaid
flowchart TD
    QA["Ramas feature y fix"] -->|QA| CI
    MAIN["main"] -->|Producción simulada| CI
    MAN["Ejecución manual"] -->|Versión nueva o anterior| CI
    CI["Workflow reutilizable"] --> TEST["Validación, lint y tests"]
    TEST --> IMG["Docker y GHCR · vN"]
    IMG --> RENDER["Skaffold y validación del manifiesto"]
    subgraph KIND["kind temporal"]
        WEB["Traefik e Ingress"] --> SVC["Service · puerto 80"]
        SVC --> API["API · puerto 3000"]
        API --> DB["MongoDB con PVC"]
    end
    RENDER -->|Despliegue| KIND
    KIND --> CHECK["Rollout y pruebas HTTP"]
    CI -. Resultado .-> SLACK["Slack opcional"]
```

### Guía de revisión

| Qué revisar | Implementación y evidencia |
| --- | --- |
| 1 · Docker | [Arranque rápido con Compose](#entorno-local-con-docker-compose) y [Dockerfile](Dockerfile) |
| 2 · Kubernetes | [Configuración local](#configuración-local-de-kubernetes), [persistencia](#mongodb-en-kind) y [sondas](#desplegar-la-api-en-kind) |
| 3–6 · CI/CD y versiones | [Flujo y disparadores](#del-commit-al-despliegue) · [QA #14](https://github.com/Eduvent/challenge-devOps/actions/runs/52454554749) · [Producción #15](https://github.com/Eduvent/challenge-devOps/actions/runs/52455043392) · [Historial de Actions](https://github.com/Eduvent/challenge-devOps/actions/workflows/pipeline.yml) |
| 7–9 · Operación | [Rollback](#rollback), [despliegue en Bash](scripts/deploy.sh) y [diagnóstico de pods, logs y eventos](scripts/diagnose.sh) |
| Troubleshooting | [Cuatro causas y correcciones](#diagnóstico-de-broken-deployment) y [prueba del Service](#verificación-final-del-ejercicio) |
| Disponibilidad y aislamiento | [Ingress, HPA, PDB y NetworkPolicy](#disponibilidad-acceso-y-límites-del-laboratorio) |
| Automatización adicional | [Avisos de Slack](#avisos-opcionales-de-despliegue-en-slack) y [QA en runner self-hosted](#qa-manual-en-un-runner-self-hosted) |
| Observabilidad | [Dashboard de Grafana y alertas de Prometheus](#observabilidad-con-prometheus-y-grafana) |
| Google Cloud | [Artifact Registry, GKE y Cloud Storage](#evidencia-del-despliegue-en-google-cloud) |

Las ejecuciones #14 y #15 muestran el mismo commit que la prueba self-hosted. Para probar el pipeline sin cuenta de nube, sigue la [guía de QA en kind](#reproducir-qa-y-producción-simulada). Los ejercicios locales de monitoreo y la prueba en GKE se ejecutan por separado.

### Entorno local con Docker Compose

Con Docker Compose v2 y el puerto 3000 libre, ejecuta estos comandos desde la raíz del repositorio. Espera HTTP 200 en ambas consultas y 201 al crear el reporte.

```bash
docker compose up --build --wait
curl -i http://127.0.0.1:3000/health
curl -i http://127.0.0.1:3000/ready
curl -i -H 'Content-Type: application/json' \
  -d '{"title":"Prueba local","description":"Reporte de ejemplo"}' \
  http://127.0.0.1:3000/reports
```

Compose publica la API solo en `127.0.0.1:3000`. La API se conecta a `mongodb:27017` por la red interna de Compose. MongoDB queda sin puerto publicado en el host. Para detener y reanudar el entorno conservando los contenedores, usa `docker compose stop` y `docker compose start`.

La imagen `reports-api:v1` usa Node 24 y ejecuta el proceso como el usuario `node`. El Dockerfile instala las dependencias de producción con `npm ci` antes de copiar `src/` para reutilizar esa capa cuando solo cambia el código. Compose inyecta la URI en tiempo de ejecución. El archivo `.env` queda fuera de la imagen.

### Cómo comprobar la disponibilidad

| Prueba local | Resultado observado |
| --- | --- |
| Inicio con MongoDB disponible | `/health` y `/ready` devolvieron 200. El POST devolvió 201. |
| `docker compose stop mongodb` | `/health` mantuvo el 200. El ping de `/ready` falló con 503 en unos 2 segundos. |
| `docker compose start mongodb` | `/ready` volvió a 200 sin reiniciar la API. |
| `docker run --rm reports-api:v1` sin URI | El proceso terminó antes de escuchar con `Falta la variable de entorno MONGODB_URI`. |

Compose espera un ping exitoso de `mongosh` antes de iniciar la API (`condition: service_healthy`). Así se evita que una primera conexión prematura deje cerrado el cliente de MongoDB. A continuación, `--wait` espera a que la API responda en `/ready`. Para diagnosticar un fallo, revisa `docker compose ps` y `docker compose logs --tail 50 reports-api mongodb`.

Para contrastar un reporte, reemplaza `ID` por el `id` del POST en ambos comandos.

```bash
docker compose exec reports-api cat /tmp/reports/ID.json
docker compose exec mongodb mongosh reports --quiet --eval 'db.reports.findOne({id: "ID"})'
```

La API escribe el JSON en el contenedor y luego inserta el documento con su ubicación en MongoDB. Si se reemplaza el contenedor de la API, se pierde el archivo. Esta configuración sirve para pruebas locales.

### Del commit al despliegue

[El workflow de entrada](.github/workflows/pipeline.yml) selecciona el ambiente y llama al [workflow reutilizable](.github/workflows/deploy.yml) con `service_name`, `environment` y una versión opcional. El destino es un clúster kind nuevo por ejecución, incluso para producción simulada. Al terminar se elimina el clúster. La imagen queda en GHCR y los manifiestos se guardan siete días en [Actions](https://github.com/Eduvent/challenge-devOps/actions/workflows/pipeline.yml).

| Evento | Ambiente | Imagen |
| --- | --- | --- |
| Push a `feature/**` o `fix/**` | QA | Nueva |
| Push a `main` | Producción simulada | Nueva |
| Run workflow desde `main` | QA o producción simulada | Nueva si se deja la versión vacía, existente si se indica una etiqueta |

1. El job de validación rechaza ambientes distintos de `qa` y `production`, etiquetas inválidas y producción fuera de `main`. Reserva `mongodb`, `reports-router` y `wait-for-mongo` para evitar colisiones con la base, el controlador de Ingress y el contenedor de inicio. Ejecuta Node 24, `npm ci`, lint, pruebas y ShellCheck.
2. El job de publicación prueba ambos renders y recibe permiso de escritura de paquetes. Usa `GITHUB_TOKEN` para publicar en `ghcr.io/<propietario>/reports-api:vN`. El número de ejecución del workflow de entrada es común a ambos ambientes. Fallos y reversiones pueden dejar huecos. Si una versión ya existe en un reintento, se comprueba el SHA de la imagen antes de reutilizarla. El resumen registra el commit y el digest. Para un 403, revisar los permisos de Actions y el acceso del repositorio al paquete.
3. Se carga la imagen local del runner en kind. [render.sh](scripts/render.sh) adapta los nombres y el ambiente del laboratorio, y pasa a Skaffold el mapa de la imagen ya construida. Se crea el namespace y se valida el YAML resultante con `kubectl apply --dry-run=server --validate=strict` antes de aplicar ese mismo archivo. Los manifiestos de troubleshooting permanecen separados.
4. [deploy.sh](scripts/deploy.sh) espera los rollouts y comprueba la imagen. [smoke.sh](scripts/smoke.sh) crea un cliente temporal, valida las tres rutas, el identificador, la ubicación y el ambiente del reporte, y comprueba el aislamiento de MongoDB. Cada prueba exitosa crea un reporte. [ingress.sh](scripts/ingress.sh) prueba el host válido y uno desconocido. Si una etapa falla, se recogen diagnósticos antes de eliminar el clúster.

### Reproducir QA y producción simulada

Requisitos locales probados: Bash, Docker, Node 24, kind 0.33.0, kubectl, Skaffold 2.26.0, curl, jq y shasum. Desde la raíz, con Docker iniciado, usa un clúster dedicado. Si ya existe, reutiliza su contexto. `CLUSTER` es el nombre de kind sin el prefijo `kind-`. Ejecuta los despliegues uno a la vez porque comparten `.artifacts/`.

```bash
export CLUSTER=reports-ci
kind create cluster --name "$CLUSTER" --wait 150s
docker build -t reports-api:v1 .
scripts/test-render.sh
scripts/metrics.sh
scripts/deploy.sh qa reports-api reports-api:v1
scripts/smoke.sh qa
scripts/ingress.sh qa
kubectl -n reports-qa get pods,hpa,pdb,networkpolicy,ingress
```

Para el otro ambiente, repite los últimos cuatro comandos con `production` y el namespace `reports-production`. Para inspeccionar un fallo de QA, ejecuta `scripts/diagnose.sh qa` antes de eliminar el clúster. Compara las réplicas disponibles y los EndpointSlices, busca errores de sondas en los eventos y revisa los logs actuales y los anteriores si hubo reinicios. Si el HPA muestra métricas desconocidas al arrancar, revisa `kubectl top nodes`, `kubectl top pods -n reports-qa` y `kubectl describe hpa -n reports-qa`. Al terminar, `kind delete cluster --name reports-ci` elimina el laboratorio y sus datos locales.

### Rollback

En Actions, abre **Reports pipeline → Run workflow**, elige `main`, el ambiente y una etiqueta existente del paquete, por ejemplo `v1`. Se descarga la imagen sin reconstruirla y se usan los manifiestos de la referencia seleccionada. Se verifica en un kind nuevo. Para recuperar también la configuración hay que restaurar su revisión en Git. Ninguna de estas operaciones restaura documentos eliminados.

En el clúster local de QA, después de desplegar `v1`, probé una segunda imagen con una etiqueta de revisión diferente y recuperé la anterior en el mismo Deployment.

```bash
docker build --label org.opencontainers.image.revision="$(git rev-parse HEAD)" -t reports-api:v2 .
scripts/deploy.sh qa reports-api reports-api:v2
scripts/smoke.sh qa
kubectl -n reports-qa rollout history deployment/reports-api
kubectl -n reports-qa rollout undo deployment/reports-api
kubectl -n reports-qa rollout status deployment/reports-api --timeout=180s
kubectl -n reports-qa get deploy reports-api -o jsonpath='{.spec.template.spec.containers[0].image}'
scripts/smoke.sh qa
```

### Disponibilidad, acceso y límites del laboratorio

- **Arranque.** Al iniciar todo a la vez, la API devolvió 503 y registró `Topology is closed` después de fallar su primera conexión. Un init container usa el driver de la propia imagen para esperar un ping de MongoDB. La sonda de arranque cubre fallos posteriores durante el inicio.
- **Escalado.** El HPA mantiene entre 2 y 5 pods con objetivo del 70 % de la CPU solicitada. Skaffold recibe la plantilla sin `replicas` para conservar el escalado. El script fija dos réplicas solo al crear el Deployment. Metrics Server se instala en kind con una excepción de validación TLS para el kubelet de laboratorio. Fuera de kind usaría certificados confiables.
- **Prueba de carga.** Con `CLUSTER=reports-ci`, ejecuta `scripts/load.sh` en QA. Observa el escalado con `kubectl --context kind-reports-ci -n reports-qa get hpa -w` y, en otra terminal, los desalojos permitidos con `kubectl --context kind-reports-ci -n reports-qa get pdb -w`. Con seis clientes durante 75 segundos sobre `/health`, el HPA subió de dos a cinco réplicas y volvió a dos después de retirar la carga. La prueba mide el endpoint de vida, sin escrituras. El PDB mantuvo como mínimo una réplica ante desalojos voluntarios y permitió un desalojo con dos réplicas saludables. No cubre la caída del único nodo.
- **Red.** La NetworkPolicy permite entrar a MongoDB por TCP 27017 solo desde pods del mismo namespace con la etiqueta de la API. Requiere un CNI que aplique políticas. Las etiquetas no sustituyen la autenticación de MongoDB. Traefik observa solo su namespace de laboratorio y procesa el Ingress sin clase. El test usa un túnel temporal a localhost en el puerto 18088, sin publicar la API en Internet.
- **Contenedores.** La API y MongoDB se ejecutan sin root ni capacidades de Linux, sin tokens de Kubernetes y con seccomp del runtime. La raíz de la API es de solo lectura. Un volumen temporal en `/tmp` permite guardar reportes hasta reemplazar el pod. MongoDB conserva su PVC. Cada ambiente sigue usando una única instancia de base de datos.

### Configuración local de Kubernetes

Con Docker en ejecución, crea el clúster una sola vez con `kind create cluster --name kambista --wait 120s`. Desde la raíz del repositorio, aplica primero el Namespace y después el ConfigMap que pertenece a él.

```bash
kubectl --context kind-kambista apply -f k8s/namespace.yaml
kubectl --context kind-kambista apply -f k8s/configmap.yaml
kubectl --context kind-kambista -n reports-local get configmap reports-api -o yaml
```

El namespace `reports-local` agrupa los recursos del laboratorio. El ConfigMap define el ambiente local, el puerto 3000 de la API y una URI sin credenciales. El host `mongodb` corresponde al nombre del Service de MongoDB dentro del mismo namespace. Estos dos manifiestos solo preparan la configuración.

### MongoDB en kind

El StatefulSet ejecuta una instancia de MongoDB 8.0. Su Service interno sin IP virtual (`clusterIP: None`) permite resolver `mongodb` por DNS a la IP del pod listo. La sonda de disponibilidad comprueba que MongoDB responde a un ping antes de anunciarlo.

```bash
kubectl --context kind-kambista apply -f k8s/mongodb.yaml
kubectl --context kind-kambista -n reports-local rollout status statefulset/mongodb --timeout=240s
kubectl --context kind-kambista -n reports-local get pod,svc,pvc
kubectl --context kind-kambista -n reports-local exec mongodb-0 -- mongosh mongodb://mongodb:27017/reports --quiet --eval 'db.runCommand({ping: 1})'
```

La plantilla de almacenamiento solicita 1 GiB a la clase predeterminada del clúster. El pod `mongodb-0` monta el volumen de la solicitud `data-mongodb-0` en `/data/db`. Si Kubernetes reemplaza el pod, vuelve a usar esa solicitud. Si el PVC aparece como `Pending`, revisa los eventos del pod y del PVC. Con `WaitForFirstConsumer` el aprovisionamiento espera a que se elija un nodo para el pod.

Para verificar la persistencia guardé un documento temporal, eliminé únicamente el pod y esperé a que el reemplazo estuviera listo. Cambió el UID del pod, se conservaron el UID del PVC y el nombre del volumen, y recuperé el mismo documento a través de `mongodb:27017`. Después eliminé la colección de prueba.

El laboratorio usa una sola instancia sin autenticación. Durante su reemplazo hay una interrupción. El almacenamiento es local al nodo de kind y se pierde al eliminar el clúster. Solo cubre los datos de MongoDB. Los archivos JSON de la API se almacenan aparte.

### Desplegar la API en kind

Con MongoDB listo y el ConfigMap aplicado, construye la imagen y cárgala en el nodo de kind. El Deployment usa `IfNotPresent` para aprovechar la copia local. Si cambias el código, usa otra versión y actualiza la referencia del manifiesto.

```bash
docker build -t reports-api:v1 .
kind load docker-image reports-api:v1 --name kambista
kubectl --context kind-kambista apply -f k8s/api-deployment.yaml
kubectl --context kind-kambista -n reports-local rollout status deployment/reports-api --timeout=150s
kubectl --context kind-kambista -n reports-local get deployment,rs,pods
```

Al arrancar, la API dispone de unos dos minutos para responder en `/ready` antes de que Kubernetes reinicie el contenedor. Después, la disponibilidad depende de `/ready` y la comprobación de vida usa `/health`. Así, una caída de MongoDB puede dejar la API fuera del tráfico sin provocar reinicios por la dependencia. El timeout de la sonda (3 s) supera el tiempo de selección de servidor de MongoDB (2 s).

El Deployment pide dos réplicas. Durante una actualización puede crear una adicional y espera cinco segundos de disponibilidad continua antes de retirar una anterior. El gancho `preStop` da cinco segundos para propagar la retirada del pod antes de que Node reciba SIGTERM y cierre el servidor. Ambas réplicas dependen del mismo nodo de kind.

Probé el reemplazo con `kubectl --context kind-kambista -n reports-local rollout restart deployment/reports-api`. El ReplicaSet anterior bajó a cero y el nuevo terminó con dos pods. Observé dos réplicas disponibles en cada muestra. Antes y después del reinicio, ambas rutas devolvieron HTTP 200 dentro de cada pod. Esta prueba no mide peticiones en tránsito.

### CPU y memoria en el laboratorio

| Contenedor | CPU solicitada | Límite de CPU | Memoria solicitada | Límite de memoria |
| --- | ---: | ---: | ---: | ---: |
| API, por réplica | 50m | 500m | 128Mi | 256Mi |
| MongoDB | 150m | 1 | 256Mi | 768Mi |

En dos muestras del kubelet sin carga de clientes observé entre 3 y 4 milésimas de CPU y 38–40 MiB de memoria activa por réplica de la API. MongoDB usaba unos 53m y 128 MiB. Elegí solicitudes superiores a esa referencia y dejé margen para el arranque, las consultas y la sonda de MongoDB que ejecuta `mongosh`. Los tres pods quedan en la clase `Burstable`.

Las dos réplicas y MongoDB solicitan en conjunto 250m y 512Mi. Para una tercera réplica durante el despliegue hay que prever otros 50m y 128Mi, además de los componentes del clúster. Comprueba los valores efectivos con `kubectl --context kind-kambista -n reports-local describe pods`.

Tras aplicar los recursos, un cliente temporal hizo 20 rondas de cinco peticiones concurrentes al Service. Las 50 consultas a `/health` y las 50 a `/ready` devolvieron 200. Para dimensionar producción habría que medir también la latencia, la CPU y los picos de memoria con escrituras sostenidas en `/reports`.

### Acceder a la API en kind

El Service ClusterIP ofrece una dirección interna estable. Selecciona los pods con `app: reports-api` y dirige el puerto 80 al puerto `http` del contenedor (3000). Comprueba que los EndpointSlices muestren las dos réplicas listas.

```bash
kubectl --context kind-kambista apply -f k8s/api-service.yaml
kubectl --context kind-kambista -n reports-local get endpointslices -l kubernetes.io/service-name=reports-api -o wide
```

Desde un pod temporal del mismo namespace, prueba el DNS y el acceso por el Service. La imagen local ya contiene Node.js.

```bash
kubectl --context kind-kambista -n reports-local run service-check-$$ \
  --image=reports-api:v1 --image-pull-policy=Never --restart=Never --rm -i \
  --command -- node -e 'fetch("http://reports-api/ready", {signal: AbortSignal.timeout(6000)})
    .then(async r => { console.log(r.status, await r.text()); if (r.status !== 200) process.exitCode = 1 })'
```

Para probar desde tu equipo, deja abierto el túnel en una terminal. El comando elige un pod del Service y reenvía el tráfico directamente a ese pod. Ciérralo con Ctrl+C.

```bash
kubectl --context kind-kambista -n reports-local port-forward --address 127.0.0.1 svc/reports-api 18080:80
```

En otra terminal, el último comando crea un reporte.

```bash
curl -i http://127.0.0.1:18080/health
curl -i http://127.0.0.1:18080/ready
curl -i -H 'Content-Type: application/json' -d '{"title":"Prueba Service","description":"Prueba local"}' http://127.0.0.1:18080/reports
```

Desde el pod cliente obtuve 200, 200 y 201 en esas tres rutas. Localicé el ID del reporte con `kubectl --context kind-kambista -n reports-local logs -l app=reports-api --prefix --tail=50`. El JSON de la réplica que atendió la petición coincidió con los datos del reporte. La respuesta y el documento de MongoDB incluían además `location`. Si se reemplaza esa réplica, la ruta local puede dejar de existir aunque el documento siga en MongoDB.

### Diagnóstico de broken-deployment

Reproduje el incidente en el namespace `devops-test` de `kind-kambista` con los manifiestos originales de `origin/broken-deployment` (commit `15ea175`). La carpeta `broken-deployment/` contiene las correcciones del ejercicio. El despliegue normal usa `k8s/` en `reports-local`.

#### 1. La imagen solicitada no estaba disponible

**Síntoma.** MongoDB quedó listo. Los dos pods de la API mostraron `ErrImagePull` y después `ImagePullBackOff`, con cero reinicios.

**Diagnóstico.** Comparé la imagen de cada pod con el inventario del nodo. Los eventos de `describe` mostraron un intento de descarga desde `docker.io/library/reports-api:v0` y el mensaje `pull access denied`.

```bash
kubectl --context kind-kambista -n devops-test get pods -o wide
kubectl --context kind-kambista -n devops-test describe pods -l app=reports-api
docker exec kambista-control-plane crictl images | grep reports-api
```

**Causa.** El Deployment pedía `reports-api:v0`. El nodo tenía la imagen local `reports-api:v1` y no pudo obtener la etiqueta solicitada del registro.

**Corrección.** Cambié la etiqueta en `broken-deployment/deployment.yaml` a `v1`. Si se recrea el clúster, hay que construir y cargar la imagen como se indica en la sección de despliegue de la API.

```bash
kubectl --context kind-kambista apply -f broken-deployment/deployment.yaml
kubectl --context kind-kambista -n devops-test get rs
kubectl --context kind-kambista -n devops-test get events --sort-by=.metadata.creationTimestamp
```

**Comprobación.** El pod nuevo encontró `v1` en el nodo y registró los eventos `Created` y `Started`. Luego entró en `CrashLoopBackOff`. Los pods anteriores seguían solicitando `v0` durante la actualización. Para diagnosticar el siguiente fallo revisé los logs del pod nuevo.

#### 2. La API terminaba al cargar la configuración

**Síntoma.** La réplica con `reports-api:v1` terminaba con código 1 y entraba en `CrashLoopBackOff`. El log de la ejecución anterior mostraba `Falta la variable de entorno MONGODB_URI` en `src/config.js:6`.

**Diagnóstico.** Durante la actualización coexistían varias revisiones. Identifica la réplica de `v1` que se reinicia y sustituye `POD_V1` por su nombre. Si no hay logs anteriores, consulta los actuales sin `--previous`.

```bash
kubectl --context kind-kambista -n devops-test get pods -o wide -L pod-template-hash
kubectl --context kind-kambista -n devops-test logs POD_V1 --previous
kubectl --context kind-kambista -n devops-test get deployment reports-api -o jsonpath='{.spec.template.spec.containers[0].envFrom}'
kubectl --context kind-kambista -n devops-test get configmap reports-api -o yaml
```

**Causa.** El Deployment importa las claves del ConfigMap mediante `envFrom`. El manifiesto definía `MONGO_URL`, pero `loadConfig` exige `MONGODB_URI` antes de iniciar el servidor.

**Corrección.** Renombré la clave en `broken-deployment/configmap.yaml` conservando la URI. Renovar los pods asegura que el proceso arranque con las variables actualizadas.

```bash
kubectl --context kind-kambista apply -f broken-deployment/configmap.yaml
kubectl --context kind-kambista -n devops-test rollout restart deployment/reports-api
kubectl --context kind-kambista -n devops-test get pods
```

**Comprobación.** El nuevo pod escuchó en el puerto 3000 en QA, sin reinicios. Desde el propio pod, `/health` y `/ready` devolvieron 200. El pod seguía en `0/1` y los eventos mostraban un 404 en la sonda de disponibilidad.

#### 3. La sonda de disponibilidad consultaba una ruta inexistente

**Síntoma.** La API seguía en ejecución, pero los pods de `v1` figuraban como `Running 0/1`. Los eventos de kubelet indicaban `Readiness probe failed: HTTP probe failed with statuscode: 404`.

**Diagnóstico.** Comparé la sonda efectiva con las respuestas del mismo pod. Para reproducirlo, sustituye `POD_V1` por el nombre de un pod en ejecución.

```bash
kubectl --context kind-kambista -n devops-test get events --field-selector reason=Unhealthy
kubectl --context kind-kambista -n devops-test get deployment reports-api -o jsonpath='{.spec.template.spec.containers[0].readinessProbe.httpGet}'
kubectl --context kind-kambista -n devops-test exec POD_V1 -- node -e '(async () => {
  for (const path of ["/health", "/ready", "/readiness"]) {
    console.log(path, (await fetch("http://127.0.0.1:3000" + path)).status)
  }
})()'
```

**Causa.** La sonda pedía `/readiness` (404). En `src/app.js`, la ruta que comprueba MongoDB es `/ready` (200). Usar `/health` también habría devuelto 200, pero habría dejado de comprobar la dependencia.

**Corrección.** Cambié únicamente `readinessProbe.httpGet.path` a `/ready` en `broken-deployment/deployment.yaml`. El cambio en la plantilla del Deployment inició el reemplazo de los pods.

```bash
kubectl --context kind-kambista apply -f broken-deployment/deployment.yaml
kubectl --context kind-kambista -n devops-test rollout status deployment/reports-api --timeout=120s
kubectl --context kind-kambista -n devops-test get pods -o wide
kubectl --context kind-kambista -n devops-test get endpointslices -l kubernetes.io/service-name=reports-api -o 'custom-columns=READY:.endpoints[*].conditions.ready,PORT:.ports[*].port'
```

**Comprobación.** Las dos réplicas y MongoDB quedaron en `1/1`. Desde otro pod, ambas IP de la API respondieron 200 en el puerto 3000. La petición al Service todavía devolvía `ECONNREFUSED`.

#### 4. El Service enviaba las conexiones al puerto equivocado

**Síntoma.** Desde un cliente en `devops-test`, la petición a `http://reports-api/ready` resolvía el nombre del Service pero fallaba con `ECONNREFUSED`. Desde ese mismo cliente, las dos IP de los pods respondían 200 en el puerto 3000. Al probar una de ellas en el 8080, la conexión fue rechazada.

**Diagnóstico.** Comparé las IP de los pods con los destinos y el puerto de los EndpointSlices.

```bash
kubectl --context kind-kambista -n devops-test get pods -o wide
kubectl --context kind-kambista -n devops-test describe service reports-api
kubectl --context kind-kambista -n devops-test get endpointslices -l kubernetes.io/service-name=reports-api -o wide
```

**Causa y corrección.** El selector `app: reports-api` encontraba ambas réplicas listas, pero `targetPort: 8080` dirigía el tráfico a un puerto sin servidor HTTP. Cambié `targetPort` a `3000` en `broken-deployment/service.yaml` y conservé el puerto 80 para los clientes. Apliqué el Service con `kubectl --context kind-kambista apply -f broken-deployment/service.yaml`. Los destinos pasaron al puerto 3000 sin reemplazar los pods.

#### Verificación final del ejercicio

Después de corregir los cuatro errores originales añadí el contenedor de inicio `wait-for-mongo` para reproducir el ejercicio desde cero. Al retrasar 10 segundos la creación de MongoDB, las dos réplicas esperaron en `Init` hasta que el ping tuvo éxito. Si el arranque se demora, revisa `kubectl --context kind-kambista -n devops-test logs deployment/reports-api -c wait-for-mongo`.

Con la [imagen `reports-api:v1` cargada en kind](#desplegar-la-api-en-kind), aplica los manifiestos corregidos y prueba el Service desde un pod temporal en el mismo namespace.

```bash
kubectl --context kind-kambista apply -f broken-deployment/00-namespace.yaml
kubectl --context kind-kambista apply -f broken-deployment/
kubectl --context kind-kambista -n devops-test rollout status deployment/reports-api --timeout=120s
kubectl --context kind-kambista -n devops-test wait --for=condition=Ready pods --all --timeout=60s
kubectl --context kind-kambista -n devops-test run check-ready-$$ --image=reports-api:v1 --image-pull-policy=Never --restart=Never --rm -i --command -- node -e '
fetch("http://reports-api/ready", {signal: AbortSignal.timeout(5000)})
  .then(async r => {
    const body = await r.json()
    console.log(r.url, r.status, body)
    if (r.status !== 200 || body.status !== "ready") process.exitCode = 1
  }).catch(err => { console.error(err); process.exitCode = 1 })'
```

**Resultado observado.** MongoDB y ambas réplicas de la API quedaron en `1/1 Running`, con cero reinicios. El cliente obtuvo HTTP 200 y `{"status":"ready"}` a través del Service.

### Avisos opcionales de despliegue en Slack

El job `notify` espera a `check` y `release`. Si falla la validación y se omite el despliegue, informa del fallo de validación. En los demás casos usa el resultado de `release`. El aviso incluye servicio, ambiente, versión solicitada, resultado y enlace a Actions. Las cancelaciones quedan fuera. Las alertas locales de Prometheus se consultan por separado.

1. Crea una aplicación en [Slack](https://api.slack.com/apps) dentro de un workspace de pruebas. Habilita [Incoming Webhooks](https://docs.slack.dev/messaging/sending-messages-using-incoming-webhooks/), elige **Add New Webhook to Workspace** y autoriza el canal de destino.
2. En tu fork, abre **Settings → Secrets and variables → Actions → New repository secret**. Guarda la URL como `SLACK_WEBHOOK_URL`. Evita incluirla en archivos, capturas o logs.
3. En un canal de pruebas autorizado, ejecuta **Reports pipeline** desde una revisión que incluya esta integración. Selecciona QA y una versión publicada para comprobar el éxito. Para probar la ruta de error, usa `v0` en una ejecución manual de QA. La validación la rechaza antes de publicar una imagen y esa ejecución quedará marcada como fallida.

Si falta el secreto, el script omite el envío. Si Slack falla, el job genera una advertencia y conserva el resultado del despliegue. El secreto solo se entrega al paso de notificación. Para probar el formato, los errores y la ausencia de secreto sin enviar mensajes, ejecuta `node --test test/notify-slack.test.js`.

En `#deployments`, Reports CI avisó del [fallo controlado de QA #12](https://github.com/Eduvent/challenge-devOps/actions/runs/52452928742) al rechazar `v0` antes del despliegue. También confirmó [QA #11](https://github.com/Eduvent/challenge-devOps/actions/runs/52452915574) y [producción simulada #13](https://github.com/Eduvent/challenge-devOps/actions/runs/52453364727). Los avisos aparecen en orden de finalización.

![Reports CI en Slack con un rechazo de versión y dos despliegues correctos](docs/slack.jpg)

### QA manual en un runner self-hosted

La [ejecución #1](https://github.com/Eduvent/challenge-devOps/actions/runs/52455056800) del commit [`9239ff6`](https://github.com/Eduvent/challenge-devOps/commit/9239ff659c312edd7161a87f8440f5c1b7f3ef24) terminó en **3 min 47 s** en una VM temporal de Compute Engine. En [Set up job](https://github.com/Eduvent/challenge-devOps/actions/runs/52455056800/job/162270119824) aparece el runner `reports-52455056800`. Los [metadatos públicos del job](https://api.github.com/repos/Eduvent/challenge-devOps/actions/jobs/162270119824) permiten comprobar el mismo nombre, la etiqueta `self-hosted` y el resultado `success`.

![GitHub Actions muestra el runner reports-52455056800 en la VM reports-runner y las etapas de QA completadas](docs/self-hosted.jpg)

La API respondió 200 en `/health` y `/ready`, y 201 en `POST /reports`. El job eliminó el clúster kind al terminar. Tras el desregistro automático del runner, retiré la VM, el disco y la red temporal.

#### Repetir la prueba en una VM nueva

El [workflow de QA](.github/workflows/self-hosted.yml) ejecuta lint, tests, build local, render con Skaffold, despliegue en kind y pruebas de API, Ingress, HPA y PDB. Usa `contents: read`. La imagen queda en la VM para evitar colisiones con las versiones de GHCR. El pipeline de push mantiene sus runners de GitHub y sus avisos de Slack.

1. Revisa el commit de `main` y los workflows del fork. Solo el propietario de `Eduvent/challenge-devOps` puede iniciar este job desde `main`. En otro fork personal adapta la condición del repositorio en el workflow y usa ese mismo fork en `REPO` abajo.
2. Prepara una VM Ubuntu 24.04 x64 nueva con Docker, sin cuenta de servicio ni acceso a redes de trabajo. Usa [prepare-runner.sh](scripts/prepare-runner.sh) como script de arranque con privilegios de root. Espera a ver `runner-ready`. El grupo Docker da control del host, por eso se descarta la VM completa.
3. En Actions ejecuta **Reports QA on disposable runner** en `main`. Comprueba el SHA y copia el ID numérico de la URL de la ejecución en cola.
4. Desde el equipo de administración, asigna ese ID a `RUN_ID` y el destino SSH de la VM a `HOST`. Envía la configuración de un solo uso por entrada estándar a través de una conexión privada autenticada.

```bash
REPO=Eduvent/challenge-devOps
gh api -X POST "repos/$REPO/actions/runners/generate-jitconfig" \
  -f name="reports-$RUN_ID" -F runner_group_id=1 \
  -f 'labels[]=self-hosted' -f 'labels[]=linux' -f 'labels[]=x64' \
  -f "labels[]=reports-qa-$RUN_ID" --jq .encoded_jit_config |
  ssh "$HOST" 'cd /home/runner && read -r jit && sudo -u runner ./run.sh --jitconfig "$jit"'
```

5. Comprueba los resultados en Actions y que el runner desapareció de **Settings → Actions → Runners**. Elimina VM, disco y red temporal incluso si falla el job. En el laboratorio se usa SSH mediante IAP y borrado automático de la VM a los 30 minutos como respaldo.

En un repositorio público, la etiqueta dirige el trabajo y no constituye una barrera de seguridad. Evita registrar equipos personales o aceptar código de PR externos en esta VM.

### Observabilidad con Prometheus y Grafana

Blackbox Exporter consulta `/ready` a través del Service cada cinco segundos. Durante una prueba de aislamiento del cliente, `probe_success` cayó a 0 mientras `up` permaneció en 1. Prometheus siguió recibiendo métricas y activó la alerta `ReportsNotReady`. Al retirar el bloqueo, la sonda volvió a recibir HTTP 200 y la alerta se resolvió.

![Dashboard de Grafana con fallo y recuperación de la sonda y tiempos de espera de tres segundos](monitoring/dashboard.png)

[Reproducir el ensayo, consultar las métricas y verificar las alertas](monitoring/README.md). El laboratorio funciona en kind, separado del pipeline y de GKE.

### Evidencia del despliegue en Google Cloud

Probé la API en GKE Autopilot en `us-central1` con una imagen privada de Artifact Registry. Las dos réplicas y MongoDB quedaron listas con cero reinicios. El volumen de MongoDB se vinculó a un disco de 1 GiB.

`POST /reports` respondió **201**. [La prueba](scripts/verify-gke.sh) comparó la respuesta completa con el documento de MongoDB y comprobó que el JSON de Cloud Storage coincidía al excluir `location`, que se añade después de guardar el archivo.

![GKE con tres pods listos, PVC vinculado, digest de la imagen v1 y metadatos del objeto JSON](gke/evidence.svg)

*Salida de gcloud y kubectl antes de retirar el clúster. Se omitieron las columnas de red y los identificadores de infraestructura.*

#### Capturas de la consola de Google Cloud

**Artifact Registry.** La versión `v1` de `reports-api` muestra el prefijo `bc3c5dc8fbd3` del digest utilizado en GKE. El registro privado y GHCR tienen versiones independientes.

![Artifact Registry muestra reports-api con etiqueta v1 y digest bc3c5dc8fbd3](gke/artifact-registry.jpg)

**Cloud Storage.** El reporte `ff44889c-3ded-499d-adb8-c9da8ecc6893.json` ocupa 142 bytes. La consola abrevia el nombre y muestra la hora de Lima, equivalente a las 04:26:31 UTC del 29 de diciembre.

![Cloud Storage muestra el objeto JSON de 142 bytes creado por la API](gke/cloud-storage.jpg)

[Reproducir la prueba en GKE y retirar los recursos](gke/README.md). Este ensayo se ejecutó desde la CLI. Los despliegues automáticos en GitHub Actions siguen usando kind y GHCR.
