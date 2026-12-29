# Observabilidad local de Reports API

Blackbox Exporter hace una petición HTTP al Service desde otro pod. Prometheus recoge el resultado cada 5 segundos y evalúa las alertas. Grafana consulta Prometheus. Los tres comparten un pod en `reports-monitoring`, usan loopback y se consultan por port-forward. La configuración se carga con Kustomize. No requiere Helm, GCP, claves de API ni cambios en la aplicación.

## Arranque

Desde la raíz del clon, con Docker, kubectl y el clúster local `kind-kambista` del README principal. Primero asegúrate de que la API y MongoDB estén listos en `reports-local`.

```bash
kubectl --context kind-kambista -n reports-local get pods,svc
kubectl --context kind-kambista apply -k monitoring
kubectl --context kind-kambista -n reports-monitoring rollout status deployment/observer --timeout=240s
kubectl --context kind-kambista -n reports-monitoring port-forward --address 127.0.0.1 deployment/observer 13000:3000 19090:9090
```

Abre [Grafana](http://127.0.0.1:13000/d/reports-ready/reports), [targets](http://127.0.0.1:19090/targets) y [alertas](http://127.0.0.1:19090/alerts). Deja abierta la terminal del túnel. Si reemplazas el pod, reinicia el port-forward. El panel viene configurado para lectura anónima local. Mantén los puertos en 127.0.0.1.

## Interpretación

La sonda resuelve `reports-api.reports-local.svc.cluster.local`, requiere HTTP 200 sin redirecciones y busca el estado ready en el cuerpo. La ruta ejecuta un ping a MongoDB. La sonda tiene 3 s de plazo y el scrape tiene 4 s. Una respuesta correcta acredita disponibilidad desde este cliente en ese instante. En `reports-local` prueba la escritura con [POST /reports a través del Service](../README.md#acceder-a-la-api-en-kind). En QA y producción simulada, [smoke.sh](../scripts/smoke.sh) automatiza esa comprobación.

| PromQL | Pregunta |
| --- | --- |
| `up{job="reports-ready"}` | ¿Prometheus obtuvo las métricas del exporter? |
| `probe_success{job="reports-ready"}` | ¿La petición superó las comprobaciones HTTP? |
| `probe_http_status_code{job="reports-ready"}` | ¿Qué código se recibió? Cero indica que no se recibió respuesta HTTP. |
| `probe_duration_seconds{job="reports-ready"}` | ¿Cuánto duró el intento, incluidos los fallidos? |
| `avg_over_time(probe_success{job="reports-ready"}[5m])` | ¿Qué fracción de las sondas registradas en los últimos cinco minutos tuvo éxito? |

El porcentaje usa las muestras disponibles. Un hueco de telemetría no cuenta como éxito ni como fallo. Por eso se muestra también el estado de recolección.

## Reproducir la interrupción

Espera a que haya varias muestras correctas. Desde otra terminal ejecuta una vez:

```bash
scripts/test-monitoring.sh
```

El script crea una NetworkPolicy temporal de salida sobre el cliente de monitoreo, permite DNS y bloquea el acceso HTTP a la API. Requiere un CNI que aplique NetworkPolicy. Se probó en kind con Kubernetes 1.37. El script espera la alerta, retira la política y comprueba la recuperación. Si se interrumpe de forma abrupta, revisa `kubectl --context kind-kambista -n reports-monitoring get networkpolicy` y elimina únicamente la política residual `simulate-outage-<PID>`.

![Grafana muestra el fallo de la sonda durante unos 25 segundos y la recuperación del HTTP 200](dashboard.png)

En la captura, entre las 04:48:20 y las 04:48:45 UTC, los intentos agotaron su plazo de 3 segundos. Durante el bloqueo, otra petición al Service desde un pod de la API obtuvo 200. Al final del intervalo, la sonda ya había vuelto a 1 y se veía el efecto de los fallos anteriores en el 75 % de éxito. Es un ensayo de conectividad del cliente, no una medición mensual de disponibilidad.

- **ReportsNotReady** se activa tras 15 s de sondas fallidas. Con `up=1`, revisa el código HTTP, el DNS, las políticas, los EndpointSlices y la conexión de la API con MongoDB.
- **ReportsProbeMissing** se activa si el scrape falla o falta su serie durante 15 s. Revisa los targets de Prometheus y los logs del exporter. Las alertas se evalúan cada 5 s y se consultan en Prometheus sin enviar notificaciones externas.

Prueba los casos de telemetría ausente sin alterar el clúster:

```bash
docker run --rm --network none -v "$PWD/monitoring:/check:ro" -w /check --entrypoint /bin/promtool prom/prometheus:v3.17.0 test rules rules.test.yml
```

## Límites y retiro

Prometheus guarda hasta 6 horas de muestras con un objetivo de 256 MB en un volumen temporal. Reemplazar el pod borra el histórico. Si cae el pod completo, también cae el evaluador de alertas. En un servicio productivo separaría la monitorización del sistema observado, con almacenamiento persistente y una comprobación externa.

Para cerrar el acceso local usa Ctrl+C en la terminal del túnel. Para retirar también los componentes y sus muestras, elimina el namespace dedicado con `kubectl --context kind-kambista delete namespace reports-monitoring`.
