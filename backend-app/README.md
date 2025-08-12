# backend-app



## how it works

1. Сервер запускается и слушает порт 8080.

2. Когда вы отправляете GET-запрос на http://backend-url:8080/api/v1/sum?a=5&b=3, сервер:
    - Извлекает параметры a и b из URL.
    - Преобразует их в числа.
    - Вычисляет сумму и возвращает результат (в данном случае 8).

## how to use
Пример запроса и ответа:

Запрос:
```
GET /api/v1/sum?a=5&b=3 HTTP/1.1
Host: localhost:8080
```
or
```
curl "http://backend-url:8080/api/v1/sum?a=5&b=3"
```

Ответ:
```
HTTP/1.1 200 OK
Content-Type: text/plain; charset=utf-8
Content-Length: 1

8
```