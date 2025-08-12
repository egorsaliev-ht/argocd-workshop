# GitOps репозиторий для кластера k8s-infra

* Полезную нагрузку размещать в папке ./tenants
* Так как используется umbrella helm чарт, то в values.yaml необходимо добавить в самом начале родительский чарт, чтобы настройки применились для него, как для вложенного
```
helm_name:
    foo: bar
```
https://blog.devops.dev/stop-cloning-helm-charts-enough-b40fb5d67ac7


Начальная инициализация кластера проводится через установку ArogCD через helm secrets, окончальтельная доработка через kustomize

# Gitops репозиторий

<details>
<summary>Первичная установка и настройка</summary>
Установка:

1. установить следующие пакеты:
    * helm (https://helm.sh/docs/intro/install/)
    * sops (https://github.com/getsops/sops#1download)
    * age (https://github.com/FiloSottile/age#installation)
2. Установить плагин helm-secret

    ```
    helm plugin install https://github.com/jkroepke/helm-secrets --version v4.5.0
    ```

3. Генерируем ключ и создаем секрет:
   * age-keygen -o key.txt (*ключ не должен находится в репозитории держите его в недежном месте*)
   * готовим secrets.yaml с токенами доступа к репозиториям c helm чартами и gitops репозиторию

    ```
    configs:
        repositories:
            infra:
            password: <AccessToken>
            project: default
            type: git
            url: <RepoUrl>
            username: <TokenName>
    ```

4. Выполнить команду в терминале для добавления ключа в переменные окружения:

    ```
    export SOPS_AGE_KEY_FILE=$(pwd)/key.txt
    export SOPS_AGE_RECIPIENTS=<публичный ключ из key.txt>
    ```
* Опционально можно создать файл `.profile` и активировать энваронмент через команду

  ```
  source ./.profile
  ```

5. Создать namespace и секрет для argocd с помощью которого будет производится расшифровка секретов при деплое приложений.

    ```
    kubectl create namespace argocd
    kubectl -n argocd create secret generic helm-secrets-private-keys --from-file=key.txt
    ```

5. Шифруем values с доступом к репозиториям созданный на шаге 3.

    ```
    helm secrets encrypt -i ./bootstrap/base/secrets.yaml
    ```

6. Разворачиваем argocd

    ```
    helm secrets -n argocd install argocd ./bootstrap/base/ -f ./bootstrap/base/values.yaml -f ./bootstrap/base/secrets.yaml
    ```

7. Разворачиваем aplicationset

    ```
    kubectl apply  -k ./bootstrap/overlays/default/
    ```

</details>

---
Добавление приложения:

* если у вас нет ключа шифрования, получите его из k8s.
  * выполните команду

    ```
    kubectl -n argocd get secret helm-secrets-private-keys -o jsonpath="{.data.key\.txt}" | base64 -d > key.txt
    ```
  * И затем

    ```
    export SOPS_AGE_KEY_FILE=$(pwd)/key.txt
    export SOPS_AGE_RECIPIENTS=<публичный ключ из key.txt>
    ```

 1. Сделайте саб директорию в tenants
 2. Добавьте helm чарт
 3. Создайте values.yaml c параметрами для helm, если есть сенситив данные (пароли, токены), которые вы хотите зашифровать,  перенесите их в файл secrets.yaml

 4. Зашифруйте secrets.yaml полученным ранее ключем

    ```
    helm secrets encrypt -i secrets.yaml
    ```

 5. Сделайте коммит

* Для расшифровки секрета, для изменения данных, выполните

    ```
    helm secrets decrypt -i secrets.yaml
    ```

    Затем, зашифруйте заново.
