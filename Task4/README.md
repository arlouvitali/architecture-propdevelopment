# Task4 — RBAC

Цель: организовать ролевой доступ к кластеру Kubernetes и отразить оргструктуру. Решение реализовано через Helm-чарт, где пользователи представлены как ServiceAccount в соответствующих namespace, а права задаются ClusterRole и привязками RoleBinding.

## Предварительные условия

- Minikube уже запущен и текущий контекст kubectl указывает на кластер Minikube.
- Установлены kubectl и Helm.

Проверить:
- kubectl config current-context
- helm version

Необходимо сделать скрипты исполняемыми (однократно):
- chmod +x ./Task4/*.sh

## Значения Helm (values.yaml)

По умолчанию:
- enableUsers: false
- enableRoles: false
- enableBindings: false
- namespaces: [client-zone, owner-zone, accounting]
- serviceAccounts: platform-admin (rbac-system), alice (client-zone), bob (accounting), charlie (owner-zone)
- roleBindings: привязка перечисленных SA к ролям propdev-* (для alice/bob/charlie)
- platform-admin: ServiceAccount в rbac-system с ClusterRoleBinding к cluster-admin (создаётся всегда)

## Запуск по шагам

Для запуска необходимо выполнить из корня репозитория:

1) Создание пользователей (ServiceAccount) и namespace:
- ./Task4/01-users-helm.sh

2) Создание ролей (ClusterRoles):
- ./Task4/02-roles-helm.sh

3) Привязка пользователей к ролям (RoleBinding/ClusterRoleBinding):
- ./Task4/03-bindings-helm.sh
