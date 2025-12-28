# Task5 — Управление трафиком внутри кластера Kubernetes

Цель: развернуть 4 сервиса (Nginx) в одном namespace через Helm, назначить им метки, применить сетевые политики так, чтобы трафик был разрешён только между связанными парами:
- front-end ↔ back-end-api
- admin-front-end ↔ admin-back-end-api

Все остальные взаимодействия должны быть запрещены.

## Предварительные условия

- Minikube уже запущен (minikube start --cni=calico) и текущий контекст kubectl указывает на кластер Minikube.
- Установлены kubectl и Helm.

Проверить:
- kubectl config current-context
- helm version

Необходимо сделать скрипты исполняемыми (однократно):
- chmod +x ./Task5/*.sh

## 1) Создание сервисов через Helm

Скрипт создаст namespace (если нет) и поставит релиз с 4 приложениями (Nginx), каждому назначены нужные метки.

- По умолчанию namespace: `task5`, релиз: `nginx-fourapps`
- Можно переопределить: `./01-deploy-services-helm.sh <namespace> <release>`

Команда:
```bash
./Task5/01-deploy-services-helm.sh
```  

Проверить ресурсы:
```bash
kubectl -n task5 get pods,svc -o wide
```

Ожидаемые имена сервисов/подов:
- front-end-app (role=front-end)
- back-end-api-app (role=back-end-api)
- admin-front-end-app (role=admin-front-end)
- admin-back-end-api-app (role=admin-back-end-api)

## 2) Применение сетевой политики

Файл политики: `non-admin-api-allow.yaml`

- Содержит:
  - default-deny для ingress (запрещает весь входящий трафик в namespace)
  - allow-правила для пар front-end ↔ back-end-api и admin-front-end ↔ admin-back-end-api (TCP/80)

Применение:
```bash
kubectl -n task5 apply -f Task5/non-admin-api-allow.yaml
```

3) Проверка соединений

Для проверки сетевых политик используются временные pod’ы на базе образа alpine.
Pod’ы запускаются с флагом --restart=Never, чтобы избежать ложных ошибок CrashLoopBackOff и сообщений timed out waiting for the condition.

Разрешённые соединения возвращают HTML-страницу Nginx.
Запрещённые соединения завершаются по таймауту или с ошибкой.

# Разрешённые соединения
## front-end -> back-end-api (разрешено)
kubectl -n task5 run fe-test \
  --rm -i -t \
  --restart=Never \
  --image=alpine \
  --labels role=front-end \
  --command -- \
  sh -c "wget -qO- --timeout=2 http://back-end-api-app && echo ALLOWED"

## admin-front-end -> admin-back-end-api (разрешено)
kubectl -n task5 run admin-fe-test \
  --rm -i -t \
  --restart=Never \
  --image=alpine \
  --labels role=admin-front-end \
  --command -- \
  sh -c "wget -qO- --timeout=2 http://admin-back-end-api-app && echo ALLOWED"

# Запрещённые соединения
## front-end -> admin-back-end-api (запрещено)
kubectl -n task5 run fe-deny \
  --rm -i -t \
  --restart=Never \
  --image=alpine \
  --labels role=front-end \
  --command -- \
  sh -c "wget -qO- --timeout=2 http://admin-back-end-api-app || echo DENIED"

## admin-front-end -> back-end-api (запрещено)
kubectl -n task5 run admin-fe-deny \
  --rm -i -t \
  --restart=Never \
  --image=alpine \
  --labels role=admin-front-end \
  --command -- \
  sh -c "wget -qO- --timeout=2 http://back-end-api-app || echo DENIED"

## Структура
- helm chart: `Task5/helm-nginx-4apps/`
- скрипт деплоя: `Task5/01-deploy-services-helm.sh`
- политика сети: `Task5/non-admin-api-allow.yaml`
