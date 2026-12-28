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

### Resumen

Un solo workflow reutilizable construye la imagen, la publica con una versión `vN`, la prueba en un clúster kind temporal y, si GCP está configurado, la despliega en GKE.

| Evidencia | Resultado |
|---|---|
| [QA](https://github.com/joaquinkut-m/challenge-devOps/actions/runs/52344925987), por push a `feature/**` | Publicó `v7` y desplegó en kind y GKE |
| [Producción](https://github.com/joaquinkut-m/challenge-devOps/actions/runs/52345754605), por push a `main` | Publicó `v8` y desplegó en kind y GKE |
| [Rollback](https://github.com/joaquinkut-m/challenge-devOps/actions/runs/52346351806), lanzado a mano | Devolvió producción a `v7` sin reconstruir la imagen |

| Carpeta | Contenido |
|---|---|
| `k8s/` | Manifiestos de la API y MongoDB |
| `.github/workflows/` | `pipeline.yml` decide el ambiente y `deploy.yml` despliega |
| `scripts/` | Despliegue, verificación, diagnóstico y pruebas |
| `broken-deployment/` | Manifiestos corregidos del troubleshooting |
| `monitoring/`, `gcp/` | Bonus: Prometheus y Grafana, y recursos de GCP |
| `docs/` | Capturas del despliegue en GCP |

### Arquitectura y decisiones

**Red y ambientes.** Cada ambiente usa su namespace (`reports-qa` o `reports-production`). El Service `reports-api` recibe tráfico interno en el puerto 80 y lo dirige al 3000 de los pods. La API llega a MongoDB por el Service `mongodb:27017`. El ConfigMap no contiene credenciales y el código de la API permanece intacto.

**Imagen.** Una etapa separada instala las dependencias de producción desde el lockfile. Node 24 se ejecuta como UID 1000 y con el sistema de archivos de solo lectura.

**Datos.** MongoDB tiene una réplica, sin persistencia ni autenticación: es un laboratorio. En kind los reportes se guardan en el disco temporal de cada pod y en GKE, en Cloud Storage. Para datos reales añadiría almacenamiento persistente, autenticación con secretos y copias de seguridad.

**Arranque.** Con el driver `mongodb` 8.0.0, si falla la primera conexión el proceso queda en `Topology is closed` y no se recupera. Como el código no se modifica, un `initContainer` espera a MongoDB y la sonda de arranque usa `/ready`, de modo que Kubernetes reinicia un proceso que no llegó a conectar.

**Salud.** La sonda de vida usa `/health` y la de disponibilidad, `/ready`. Si MongoDB cae después de arrancar, el pod sale del tráfico sin reiniciarse y vuelve solo cuando MongoDB responde.

**Actualizaciones sin cortes.** El despliegue permite una réplica adicional y ninguna indisponible. La API cierra el puerto en cuanto recibe SIGTERM, así que un `preStop` de 5 segundos da tiempo a retirar el pod del Service. En dos rollouts seguidos bajo carga (`scripts/load-test.sh reports-qa`) pasé de 18 conexiones rechazadas a 0. Con el HPA escalando a cuatro réplicas durante la prueba, las 135 255 peticiones respondieron 200.

**Escalado.** El HPA mantiene entre 2 y 4 réplicas con un objetivo de CPU del 70 %. El Deployment no fija `replicas`, porque cada `apply` desharía ese escalado. Al crearlo, `deploy.sh` parte de 2 para no depender de que el HPA ya funcione. En kind, escalar por CPU necesita metrics-server, que instala `scripts/monitoring.sh`; sin él se mantiene el mínimo de 2.

**Disponibilidad.** El PodDisruptionBudget exige una réplica disponible ante desalojos voluntarios. No protege de la caída del único nodo de kind.

**Acceso a MongoDB.** Una NetworkPolicy deja entrar solo a la API de su namespace, y `verify.sh` lo comprueba en cada despliegue. Probé también a cerrar la entrada a la API y lo descarté: en kind, `kindnet` pasa cada conexión nueva a un pod con política por una cola en espacio de usuario, el rendimiento bajó unas siete veces y hubo 30 timeouts durante dos rollouts.

### Ejecución local

Desde la raíz con Bash (en Windows recomiendo WSL2), Git, Docker con Compose v2, Node 24, ShellCheck, Skaffold 2.16.1, kind 0.31.0 (Kubernetes 1.35) y un kubectl compatible. En una copia extraída de ZIP, ejecutar primero `chmod +x scripts/*.sh gcp/*.sh`.

```bash
npm ci --ignore-scripts
scripts/check.sh
docker compose up --build -d --wait
curl -fsS http://127.0.0.1:3000/health
curl -fsS http://127.0.0.1:3000/ready
curl -fsS -H 'Content-Type: application/json' -d '{"title":"Prueba","description":"Prueba local"}' http://127.0.0.1:3000/reports
docker compose down
kind create cluster --name kambista --wait 120s
scripts/deploy.sh qa reports-api reports-api:v1
```

Compose deja la imagen local para kind. También se puede construir con `docker build -t reports-api:v1 .`. Para simular producción, cambiar `qa` por `production` en deploy.sh. El script comprueba el contexto, carga la imagen, aplica el namespace y valida el YAML generado por Skaffold en `.artifacts/` con `kubectl apply --dry-run=server --validate=strict` antes de aplicar los recursos. Espera ambos rollouts y ejecuta peticiones desde un pod por DNS del Service. Se esperan 200, 200 y 201, con identificador, ubicación y ambiente correctos. Cada verificación crea un reporte.

### Automatización y rollback

Habilitar Actions en el fork y permitir escritura en paquetes. Un único workflow Kambista llama a deploy.yml mediante `workflow_call`. Los pushes a `feature/**` y `fix/**` seleccionan QA y los de `main` seleccionan producción. Se rechaza cualquier otro ambiente. Cada ejecución crea un kind temporal. QA prueba además el escenario corregido en `devops-test`.

Sin GCP, el workflow publica en `ghcr.io/<propietario>/reports-api:vN` con GITHUB_TOKEN; con GCP, en Artifact Registry (ver Bonus: GCP). N es el número de ejecución del workflow llamador, compartido entre ambientes. Puede haber saltos por fallos y despliegues manuales. El resumen registra imagen y digest. El workflow no sobrescribe una etiqueta que ya existe: un reintento reutiliza la imagen si es del mismo commit, la construye si aún no existe y falla si pertenece a otro commit o si no puede consultarla, por ejemplo por un corte de red. Requiere que el token pueda leer el paquete, porque GHCR responde `denied` cuando el paquete aún no existe. Producción solo se acepta desde `main`, también al lanzarla a mano. Ante un 403 revisar permisos del paquete para el fork.

Para volver atrás desde Actions, con el workflow ya en main, abrir Kambista → Run workflow, elegir ambiente (para producción, desde la rama `main`) e indicar una etiqueta publicada y verificada en el registro en uso, por ejemplo `v7`. Se descarga esa imagen y se aplican los manifiestos de la referencia seleccionada. Dejar la versión vacía genera una nueva. El rollback de imagen no restaura datos. En el clúster local, tras desplegar `v1`, publicar una segunda versión y volver a la primera:

```bash
docker build -t reports-api:v2 .
scripts/deploy.sh qa reports-api reports-api:v2
kubectl -n reports-qa rollout history deployment/reports-api
kubectl -n reports-qa rollout undo deployment/reports-api
scripts/verify.sh reports-qa reports-api qa
```

### Bonus: monitoreo y avisos

`scripts/monitoring.sh reports-qa` instala en kind metrics-server, Prometheus, Grafana, kube-state-metrics y blackbox-exporter, y falla si alguna métrica no llega. En Actions se ejecuta en cada despliegue de QA. Cada `port-forward` ocupa su terminal.

```bash
scripts/monitoring.sh reports-qa
kubectl -n monitoring port-forward svc/grafana 3001:3000      # http://localhost:3001
kubectl -n monitoring port-forward svc/prometheus 9090:9090   # http://localhost:9090/alerts
```

La API no publica métricas y su código no se modifica, así que la mido desde fuera: Prometheus llama a `/ready` a través del Service, igual que un cliente, y toma réplicas, reinicios, CPU y memoria de Kubernetes. No hay métricas por ruta ni tasa de errores de las peticiones reales; para eso habría que instrumentar la API.

| Alerta | Se activa cuando |
|---|---|
| `ReportsApiNotReady` | `/ready` no responde 200 durante 30 s |
| `ReportsReplicasUnavailable` | Hay réplicas no disponibles durante 3 min |
| `ReportsContainerRestarting` | Un contenedor se reinicia más de 2 veces en 10 min |
| `ReportsHpaAtMaximum` | El HPA lleva 10 min en su máximo |

Las alertas se ven en Prometheus y en Grafana; no hay Alertmanager que las envíe. Para provocar la primera: `kubectl -n reports-qa scale deployment/mongodb --replicas=0`, y volver a `--replicas=1` para resolverla.

**Slack.** Al terminar cada ejecución, `scripts/notify-slack.sh` envía ambiente, resultado, imagen y enlace. Para activarlo, crear un Incoming Webhook en Slack y guardarlo como secreto `SLACK_WEBHOOK_URL` del repositorio. Sin el secreto no hace nada, y un fallo al notificar no cambia el resultado del despliegue.

**Lo que no incluí.** Un runner self-hosted en un fork público permitiría que un pull request ajeno ejecutara código en mi máquina.

### Bonus: GCP

Si el repositorio tiene la variable `GCP_PROJECT_ID`, el mismo workflow publica en Artifact Registry en lugar de GHCR y, tras validar en kind, despliega la misma imagen en GKE Autopilot. Sin ella no usa GCP. Con Google Cloud CLI y una cuenta con facturación:

```bash
gcloud auth login
gcp/setup.sh <proyecto> us-central1 <propietario>/challenge-devOps   # tarda unos minutos
# ejecutar los tres `gh variable set` que imprime
gcp/teardown.sh <proyecto> us-central1                               # borra clúster y bucket
```

- **Acceso sin claves.** GitHub obtiene credenciales temporales con Workload Identity Federation, y solo desde este repositorio. No hay ninguna clave de GCP guardada.
- **Versiones.** El registro usa etiquetas inmutables: GCP rechaza sobrescribir una versión. Para volver atrás solo sirven las publicadas en ese registro, no las anteriores de GHCR.
- **Reportes.** La API los guarda en Cloud Storage mediante `REPORTS_BUCKET`, sin cambiar su código. Su cuenta de Kubernetes solo puede crear objetos en ese bucket, no leerlos ni borrarlos.
- **Límites.** QA y producción comparten clúster y bucket, separados por namespace. El Service es interno, porque la API no tiene autenticación, y MongoDB sigue siendo efímero. El permiso del bucket es solo para el servicio `reports-api`. La regla de desplegar producción solo desde `main` está en el workflow: quien pueda escribir en el repositorio podría cambiarla. Para un uso real separaría los proyectos de GCP y exigiría una aprobación en GitHub.

Capturas del 28 de diciembre de 2026, antes de apagar el clúster:

**GKE Autopilot**, con QA y producción en marcha:

![Cargas de trabajo de GKE: mongodb 1/1 y reports-api 2/2 en reports-qa y reports-production](docs/gcp-gke.png)

**Artifact Registry**, con las versiones publicadas por el workflow:

![Versiones v4, v5, v7 y v8 de reports-api](docs/gcp-registro.png)

**Cloud Storage**, con los reportes creados por la API:

![Reportes en formato JSON dentro del bucket](docs/gcp-bucket.png)

El clúster y los pods cuestan dinero mientras existen, así que solo lo mantengo encendido durante las pruebas; la evidencia queda en las ejecuciones de Actions. Al terminar, ejecutar `teardown.sh` y `gh variable delete GCP_PROJECT_ID`; si la variable se queda, los siguientes despliegues fallarán al buscar el clúster.

Desplegar en GKE descubrió dos problemas que kind no mostraba:

- **La verificación fallaba a ratos con la API sana.** `verify.sh` llamaba al Service desde un pod de la API, y en GKE esa petición se pierde cuando el Service la devuelve al mismo pod: 22 de 40 agotaron el tiempo. Desde otro pod respondieron las 20 de 20. Ahora las peticiones salen de un pod cliente.
- **Producción se quedó con una réplica.** Tras recrear el namespace, el HPA tardó unos 4 minutos en encontrar el Deployment. Por eso el primer despliegue parte de dos.

### Diagnóstico y troubleshooting

`scripts/diagnose.sh reports-qa` reúne estado, eventos, descripciones y logs actuales y anteriores. En Actions revisar también el artefacto evidence. Para ImagePullBackOff comprobar etiqueta, contexto y carga con kind. Ante un 503 en /ready revisar primero los logs y los EndpointSlices de MongoDB.

Reproduje los errores en kind 0.31.0 (Kubernetes 1.35) aplicando los manifiestos originales sin cambios. Cada fallo oculta al siguiente, por eso los corregí de uno en uno. Se necesita un clúster de laboratorio y la imagen local `reports-api:v1`. El script lee los originales con `git show`, sin sobrescribir los corregidos.

```bash
git fetch origin broken-deployment:refs/remotes/origin/broken-deployment
scripts/troubleshoot.sh original
```

| # | Síntoma | Causa | Corrección |
|---|---|---|---|
| 1 | `ErrImagePull` / `ImagePullBackOff` | `deployment.yaml` usa `reports-api:v0`, una imagen que no existe en el nodo ni en Docker Hub | `image: reports-api:v1`, cargada con `kind load` |
| 2 | `CrashLoopBackOff` | El ConfigMap define `MONGO_URL` y `src/config.js` exige `MONGODB_URI` | Renombrar la clave en `configmap.yaml` |
| 3 | `Running` pero `0/1` | La readiness consulta `/readiness`, que no existe en la API | `path: /ready` en `deployment.yaml` |
| 4 | Pods `1/1`, Service con `ECONNREFUSED` | `targetPort: 8080` y Node escucha en 3000 | `targetPort: 3000` en `service.yaml` |
| 5 | Solo si MongoDB tarda en arrancar: `0/1` permanente con MongoDB ya listo | La API arranca antes que MongoDB y el driver no se recupera de la primera conexión fallida | `initContainer` y `startupProbe` sobre `/ready` en `deployment.yaml` |

**1. La imagen no se descarga.** Los eventos muestran `Failed to pull image "reports-api:v0" ... pull access denied, repository does not exist`.

```bash
kubectl -n devops-test get pods
kubectl -n devops-test get events --sort-by=.metadata.creationTimestamp
scripts/troubleshoot.sh image    # corrige y pasa al siguiente fallo
```

**2. El proceso termina al arrancar.** El log dice `Error: Falta la variable de entorno MONGODB_URI`. Un cambio en el ConfigMap no llega a procesos ya iniciados, así que también hay que reiniciar el Deployment.

```bash
kubectl -n devops-test get pods    # elegir el pod en CrashLoopBackOff
kubectl -n devops-test logs <pod> --previous
kubectl -n devops-test get configmap reports-api -o yaml
scripts/troubleshoot.sh config
```

**3. El pod corre pero no está listo.** El evento es `Readiness probe failed: HTTP probe failed with statuscode: 404`. Dentro del pod, `/health` y `/ready` responden 200 y `/readiness` responde 404: falla la sonda, no la API.

```bash
kubectl -n devops-test describe pods -l app=reports-api
scripts/troubleshoot.sh probe
```

**4. Los pods están listos pero el Service no responde.** `localhost:3000/ready` da 200 dentro del pod y `reports-api:80/ready` da `ECONNREFUSED`. Los EndpointSlices tienen las IP correctas con el puerto 8080: el selector funciona y el error está en el puerto.

```bash
kubectl -n devops-test get endpointslices
for host in localhost:3000 reports-api:80; do
  kubectl -n devops-test exec deployment/reports-api -- node -e "fetch('http://$host/ready').then(r=>console.log('$host',r.status)).catch(e=>console.log('$host',e.cause.code))"
done
scripts/troubleshoot.sh fixed
```

**5. La API no se recupera si arranca antes que MongoDB.** Aparece si MongoDB tarda más que la primera sonda, por ejemplo mientras el nodo descarga la imagen. Lo reproduje aplicando MongoDB 20 segundos después que la API. MongoDB termina en `1/1`, pero `/ready` sigue en 503 y el log repite `MongoDB no disponible: Topology is closed`. Desde el mismo pod, una conexión nueva a `mongodb:27017` funciona, lo que descarta red, DNS y Service. No es un error visible en los manifiestos: depende del orden de arranque. Las etapas `probe` y `fixed` ya incluyen la corrección, así que para provocarlo hay que quitarla y arrancar la API sin MongoDB:

```bash
kubectl -n devops-test scale deployment/mongodb --replicas=0
kubectl -n devops-test patch deployment reports-api --type=json -p '[{"op":"remove","path":"/spec/template/spec/initContainers"},{"op":"remove","path":"/spec/template/spec/containers/0/startupProbe"}]'
sleep 20
kubectl -n devops-test scale deployment/mongodb --replicas=1
kubectl -n devops-test rollout status deployment/mongodb
sleep 20
kubectl -n devops-test get pods    # un pod nuevo queda en 0/1
pod=$(kubectl -n devops-test get pods -l app=reports-api --sort-by=.metadata.creationTimestamp -o name | tail -1)
kubectl -n devops-test logs "$pod" --tail=3
kubectl -n devops-test exec "$pod" -- node -e "const {MongoClient}=require('mongodb');const c=new MongoClient(process.env.MONGODB_URI);c.db().command({ping:1}).then(r=>console.log('conexión nueva',r)).finally(()=>c.close())"
scripts/troubleshoot.sh fixed
```

**Resultado.** Los tres pods quedan `1/1` y `verify.sh` obtiene por el Service `/health` 200, `/ready` 200 y `POST /reports` 201. La etapa `fixed` funciona también sin la rama remota. Para borrar el laboratorio: `kind delete cluster --name kambista`.

### Avisos de seguridad aceptados

El análisis de Orca del pull request pasó sin avisos de prioridad alta. Revisé los de prioridad media: corregí el de `compose.yaml`, donde MongoDB se ejecuta ahora sin root ni capacidades de Linux, y acepté el resto por estos motivos:

- **MongoDB sin TLS:** es un laboratorio con tráfico interno. En producción usaría TLS y credenciales.
- **`broken-deployment/`:** solo corregí los fallos del ejercicio, para que la diferencia con el original muestre el diagnóstico.
- **Tokens de Prometheus y kube-state-metrics:** los necesitan para leer datos de Kubernetes, con permisos de solo lectura.
- **UID menor que 10000 en la API y Grafana:** usan el usuario de su imagen, que no es root.
- **`metrics-server`:** es el manifiesto oficial sin cambios.

### Alcance verificado

| Prueba | Resultado |
|---|---|
| Pruebas de la API, ESLint, ShellCheck, actionlint y render de ambos ambientes | Correcto |
| Compose con MongoDB real | 200, 200 y 201 |
| Despliegue de QA y producción en kind local | Correcto |
| Rollback local de `v2` a `v1` con `rollout undo` | Correcto |
| Cinco fallos de `broken-deployment` | Reproducidos y corregidos |
| Pasos del workflow en Linux, desde un clon limpio y un clúster nuevo, con un registro local | Correcto |
| Arranque sin MongoDB y caída posterior | La API se recupera |
| HPA bajo carga | Sube de 2 a 4 réplicas |
| NetworkPolicy | MongoDB acepta a la API y rechaza a otros pods, de su namespace y de fuera |
| Alerta `ReportsApiNotReady` al parar MongoDB | Se activa en 53 s y se resuelve al volver |
| Despliegue desde mi equipo en GKE Autopilot, QA y producción | Correcto; los reportes llegan a Cloud Storage |
| Permisos de la API en el bucket | Puede crear; no puede leer, listar, reemplazar ni borrar |
| Artifact Registry | Rechaza sobrescribir una etiqueta existente |
| Aviso de Slack, con un receptor simulado | Correcto; sin probar contra Slack real |
| QA, producción y rollback en Actions, con Artifact Registry y GKE | Correcto; enlaces en el resumen |
| Publicación en GHCR y despliegue solo en kind, sin GCP configurado | Correcto en Actions, con una versión anterior |
