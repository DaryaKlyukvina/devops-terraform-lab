# Мониторинг devops-terraform-lab

Стенд запускается на одном компьютере. Terraform через встроенный ресурс terraform_data и local-exec вызывает kind, Docker и kubectl. В кластере darya-lab работают три приложения в пространстве имён monitoring.

- Python-сервис раз в 30 секунд читает публичные Git-ссылки [репозитория](https://github.com/DaryaKlyukvina/devops-terraform-lab) по HTTPS. Он отдаёт число веток, начало SHA ветки main, результат опроса и время последнего успеха через /metrics. Токен GitHub не требуется.
- Prometheus каждые 5 секунд опрашивает сервис, Grafana и себя. История хранится в локальном томе до двух суток.
- Grafana запрашивает Prometheus и обновляет дашборд каждые 5 секунд. Порты опубликованы на 127.0.0.1.

## Показ на подготовленном ноутбуке

Открой терминал в каталоге lab. До включения демонстрации экрана скопируй пароль из .local/password и войди в [Grafana](http://127.0.0.1:3000/d/darya-lab) как admin. После перезагрузки запусти Docker и выполни ./demo.sh для запуска остановленного узла и проверки стенда.

1. Запусти ./demo.sh. Покажи Ready у узла, 1/1 у трёх подов, адрес origin и результат terraform plan. Terraform отслеживает состояние своих ресурсов и контрольные суммы файлов. Фактическое состояние подов проверяет kubectl.
2. Сравни SHA в Grafana с [последним коммитом main](https://github.com/DaryaKlyukvina/devops-terraform-lab/commits/main/). Ветка с кодом стенда называется feat/local-monitoring. Для свежих данных GitHub нужен интернет. При сбое опроса останутся предыдущие значения и появится «Нет связи».
3. Открой [цели Prometheus](http://127.0.0.1:9090/targets). В [редакторе запросов](http://127.0.0.1:9090/query) выполни up, затем github_main_info и lab_requests_total по отдельности. Значение up равное 1 означает успешный сбор метрик с цели.
4. Открой [демо](http://127.0.0.1:18080/demo) несколько раз или выполни команду ниже. Через 5–10 секунд в Grafana вырастет счётчик. Он отражает локальные запросы к /demo и сбрасывается при перезапуске Python-сервиса. График за минуту использует оценку increase.

```bash
for i in {1..15}; do curl -fsS http://127.0.0.1:18080/demo; sleep 1; done
```

Команды для показа в Bash из папки lab

```bash
source ./env.sh
kubectl get nodes
kubectl -n monitoring get pods,svc,pvc
terraform state list
terraform plan
```

## Установка на другом компьютере

Проверено на Linux amd64 с Docker 29, Bash, OpenSSL, curl, kind 0.33.0, kubectl 1.37.0 и Terraform 1.17.3. Установи утилиты в PATH или в lab/bin. Нужен доступ к Docker. Имя darya-lab должно быть свободно, порты 3000, 9090 и 18080 тоже. Из каталога lab в Bash выполни один раз при первой установке

```bash
source ./env.sh
mkdir -p -m 700 .local
test -s .local/password || (umask 077; openssl rand -hex 16 | tr -d '\n' > .local/password)
docker pull grafana/grafana:13.4.0
docker pull prom/prometheus:v3.17.0
docker pull python:3.13-alpine
terraform init
terraform apply
./demo.sh
```

Для временной остановки выполни docker stop darya-lab-control-plane. Команда terraform destroy удаляет кластер вместе с томами и историей метрик. Файлы .local, bin и состояние Terraform исключены из Git.
