# Самовосстановление приложения

Docker + Ansible + Bash. Watchdog проверяет /health каждые 5 с.
Две неудачи подряд = инцидент. Восстановление: docker rm -f + ansible-playbook deploy.yml,
не более 3 попыток, затем ALERT. Все события пишутся в incidents.log.

## Требования
Ubuntu, docker.io, ansible, git, curl; пользователь в группе docker.

## Запуск
    ansible-playbook deploy.yml      # развернуть приложение
    ./watchdog.sh                    # запустить мониторинг (отдельный терминал)

## Проверка
    curl localhost:8080/crash                # авария процесса
    docker pause selfheal-app                # зависание
    cat incidents.log                        # журнал инцидента
Негативный сценарий: сломать CMD в app/Dockerfile, вызвать /crash, увидеть ALERT после 3 попыток.
