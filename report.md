## Part 1. Написание Dockerfile для всех микросервисов
### 1.1. Cоздаем Dockerfile
 - Пишем для каждого из микросервисов Dockerfile. 
    - В Dockerfile первый этап дублируется между      
      всеми сервисами (from, copy, запуск окружения maven), в финальном этапе multy-stage сборки 
      используем зависимости из папки materials (у каждого микросервиса своя зависимость)
    - Запускаем процесс сборки для каждого микросервиса (docker build . -t <name>)
    - Отдельно создаем Dockerfile для Rabbitmq и postgres c копированием в образ init.sql 
    - Командой docker images проверяем размеры каждого из созданный образов
![Проверяем размер образов](png/part1.png)
*Рис. 1: Проверяем размеры созданных образов микросервисов*
### 1.2. Cоздаем Docker Compose
 - Пишем настройки Docker Compose. 
    - Запускаем сборку Docker Compose командой:
 
      docker-compose build

![Сборка](png/part2.png)
*Рис. 2: Cобираем приложение*  

  - После сборки проверяем запускаем docker compose в фоновом режиме:

    docker-compose up -d

![Запуск](png/part3.png)  
*Рис. 3: Запускаем приложение* 
### 1.3. Тестируем сборку
  - В консоли скачиваем sudo apt install postman
  - Далее вводим "postman collection run application_tests.postman_collection.json --verbose --timeout-request 30000   --delay-request 2000".
    Задержка запуска нужна была, т.к. был рассинхрон по времени запуска тестов и сервисов
![Импорт тестов](png/part4.png)  
*Рис. 4: Тестируем*
  
## Part 2. Создание виртуальных машин
   - Скачиваем sudo apt -y install vagrant
   - Переходим в корневую папку проекта /service
   - Вводим команду sudo init vagrant ubuntu/focal64 для инициализации  
![Создаем vagrantfile](png/part5.png)  
*Рис. 5: Появился Vagrantfile*
   - Создаем папку Vagrant и переносим туда наш Vagantfile(можно сделать сразу). C помощью редактора nano
     вносим конфигурации (ОС, имя хоста, сетевой интерфейс, и указываем провайдер virtualbox)
  - Перед запуском нужно установить virtualbox (sudo apt install -y virtualbox)
![копируем vagrantfile](png/part6.png)  
*Рис. 6: Копируем с правами Vagrantfile

![настройка vagrantfile](png/part7.png)  
*Рис. 7: Настраиваем Vagrantfile

## Part 3. Docker Swarm
  - Третья часть задания делалась на Windows (wsl, затем cmd из-за нехватки ресурсов на предыдущем устройстве)
  - Добавляем в Vagrantfile три машины (менеджер и воркеры). Т.к. на макбуке место не хватало третью часть выполнил в wsl на Windows 10. Запустили vagrant up и командой vagrant status проверям успешность поднятия машин
![статус машин](png/part8.png)  
*Рис. 8: Статус машин
  - Загружаем образы из предыдущего задания на Docker Hub (docker login -> docker tag cugersha/.... -> docker pull)
![загрузка образов](png/part9.png)  
*Рис. 9: Образы загружены
  - Создаем копию docker-compose файл (docker-compose_3_2.yml) для изменения конфигурации под Docker Swarm. Меняем build на image для каждого сервиса, добавляем сервис nginx.
  - Создаем nginx.conf с настройкой прокси для gateway и session (предварительно удалив ранее проброс портов у данных сервисов) 
  - Копируем docker-compose_3_2.yml в машину manager01 командой vagrant upload ../src/services/Docker-compose_3_2.yml manager01
  ![перенос на менеджер](png/part10.png)  
*Рис. 10: Файл перенесен


  ![проверка](png/part11.png)  
*Рис. 11: Проверяем внутри manager01

  - После того как: машины запущены, compose-файл перенесен - проверим ноды запущены и поднимем наш стек сервисов
    < sudo docker stack deploy -c Docker-compose_3_2.yml cugersha_app >
  ![ноды](png/part12.png)  
*Рис. 12: Проверяем ноды

  ![запуск стека](png/part13.png)  
*Рис. 13: Запустили стек сервисов

- Создаем на локальной машине nginx.conf для настройки проксирования gateway и session сервисов. Перебрасываем файл аналогичным образом в manager01, предварительно добавив сервис nginx в настройку Docker-compose
  ![nginx](png/part14.png)  
*Рис. 14: Настройка nginx и проверка стека

  ![nginx](png/part15.png)  
*Рис. 15: Добавили nginx в docker-compose_3_2.yml


- Проверяем доступность сервисов (301 - перенаправление с nginx на gateway).
  ![curl](png/part16.png)  
*Рис. 16: Отправляем запрос на gateway-service

- Перед тестированием пробрасываем порт с локальной машины на manager01 для доступа к nginx добавив данную конфигурацию в         vagrantfile. После командой reload перезапускаем машину.

  ![проброс портов](png/part17.png)  
*Рис. 17: Проброс портов с хоста на manager01

- Меняем порты на 8080 в файле с тестами application_tests.postman_collection. Так как на локальной машине мы получаема доступ к nginx через порт 8080 (для этого ранее мы пробросили порты), а доступ к сервисам осуществляется через nginx
  ![проброс портов](png/part18.png)  
*Рис. 18: Проброс портов с хоста на manager01

- Запускаем тесты той же командой, что и в части 1 и видим, что тесты проходят:

  ![тесты](png/part19.png)  
*Рис. 19: Результат тестов Postman

- Cмотрим распределение контейнеров по узлам

  ![узлы](png/part20.png)  
*Рис. 20: Распределение контейнеров по узлам



 - Чтобы установить portainer введем команду в manager01 curl -L https://downloads.portainer.io/portainer-agent-stack.yml \
    -o portainer-agent-stack.yml скачав .yml файл с описание сервисов

 - затем запускаем стек portainer docker stack deploy -c portainer-agent-stack.yml portainer

  ![запуск portainer](png/part21.png)  
*Рис. 21: Действующие стеки

 - Пробросили еще один порт на manager01(8081) и заходим в Portainer

![открываем portainer](png/part22.png)  
*Рис.22: Открыли сервис portainer

![отчет](png/part23.png)  
*Рис. 23: Отчет portainer




