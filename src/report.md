### Part 1. Настройка **gitlab-runner**

##### Поднять виртуальную машину *Ubuntu Server 22.04 LTS*.
![alt text](images/image-8.png)
##### Установка **gitlab-runner**.  виртуальной машины
```
curl -L "https://packages.gitlab.com/install/repositories/runner/gitlab-runner/script.deb.sh" | sudo bash
sudo apt-get install gitlab-runner
```
##### Запуск **gitlab-runner** и регистрация.
```
sudo gitlab-runner start
sudo gitlab-runner register --url https://repos.21-school.ru --registration-token GR1348941hbwUiy....
	build, style, test, deploy
	shell
sudo gitlab-runner restart
sudo chmod +x /usr/bin/gitlab-runner 
```

![alt text](images/image-10.png)

![alt text](images/image-9.png)



### Part 2. Сборка

#### Этап для **CI** по сборке приложений из проекта *C2_SimpleBashUtils*.

##### В ветке **develop** cоздается файл _gitlab-ci.yml_, файл описывает процедуры CI/CD состоит из этапов: **build, style, test, deploy**.
![alt text](images/image-11.png)

##### Этап запуска сборки через мейк файл из проекта _C2_.
##### Файлы, полученные после сборки (артефакты), сохраняются в произвольную директорию со сроком хранения 30 дней.

![alt text](images/image-33.png)

![alt text](images/image-2.png)

### Part 3. Тест кодстайла

#### Этап для **CI**, который запускает скрипт кодстайла (*clang-format*).

*  Пайплайн фейлится, если не проходи кодстайл.
*  В пайплайне отобрази вывод утилиты *clang-format*.

![alt text](images/image-4.png)

```
style_step:
  stage: style
  tags:
    - style
  script:
    - cp -r materials/linters/.clang-format src/cat/.clang-format
    - cp -r materials/linters/.clang-format src/grep/.clang-format
    - cd src/cat
    - clang-format -i *.c || (echo "Code style failed in cat"; exit 1)
    - cd ../grep
    - clang-format -i *.c || (echo "Code style failed in grep"; exit 1)
```

### Part 4. Интеграционные тесты

#### Этап для **CI**, который запускает интеграционные тесты.

![alt text](images/image-5.png)
```
test_step:
  stage: test
  needs: 
    - style_step
    - build_step
  tags:
    - test
  script:
    - cd src/cat
    - make test || (echo "Test failed in cat; exiting"; exit 1)
    - cd ../grep
    - make test || (echo "Test failed in grep; exiting"; exit 1)
```
#### Этап запускается автоматически только при условии, если сборка и тест кодстайла прошли успешно  **needs:     - style_step    - build_step**


### Part 5. Этап деплоя

####  Создание второй виртуальной машины для продакшана(машина deploy)
####  Перенос исполняемых файлов на  машину deploy, которая будет играть роль продакшна

##### Настройка Локальной сети между машинами CICD - deploy
* Добавление лдополнительных сетевых адаптеров
![alt text](images/image-12.png)
* Настройка файла конфигураций
```
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan apply
```
![alt text](images/image-13.png)

##### Настройка SSH - тунеля
* Выполнение скрипта **deploy.sh** происходит пользователем *gitlab-runner*.
Необходимо задать пароль для  пользователя *gitlab-runner* (дефолтный пароль неизвестен)
```
sudo passwd gitlab-runner
sudo usermod -aG sudo gitlab-runner
su gitlab-runner
```
* Проброска SSH-туннеля от **CICD -> deploy**  из под учетной запси **gitlab-runner**

```
ssh-keygen -t rsa -b 1313
ssh-copy-id truffaumdeploy@192.168.1.57
```
![alt text](images/image-14.png)

#### Этап для **CD**, который «разворачивает» проект на другой виртуальной машине.
```
deploy_step:
  stage: deploy
  tags:
    - deploy
  when: manual
  script:
    - cd src
    - bash deploy.sh 
```
##### bash-скрипт, который при помощи **ssh** и **scp** копирует файлы, полученные после сборки (артефакты), в директорию */usr/local/bin* второй виртуальной машины
```
scp -vv cat/s21_cat truffaumdeploy@192.168.1.57:/usr/local/bin
scp -vv grep/s21_grep truffaumdeploy@192.168.1.57:/usr/local/bin
```
![alt text](images/image-15.png)
![alt text](images/image-17.png)
![alt text](images/image-16.png)

* Rquired permisions
````
sudo chmod +x /usr/bin/gitlab-runner 
chmod -R 777 gitlab-runner
````



### Part 6. Дополнительно. Уведомления

##### Настройка уведомления о успешном/неуспешном выполнении пайплайна через бота с именем «truffaumDO6CI/CD» в *Telegram*.

* Создаем бот https://t.me/BotFather
![alt text](images/image-19.png)

* Скрипт
```
#!/bin/bash
STAGE_TYPE=$1
BOT_TOKEN="7415721712:AAHX2N9d3z1lccXNlgn0E61cM2ZoEOWqoew"
CHAT_ID="895117639"

sleep 5

if [ "$CI_JOB_STATUS" == "success" ]; then
  MESSAGE="$STAGE_TYPE  $CI_JOB_NAME SUCCESS ✅ $CI_PROJECT_URL/pipelines"
else
  MESSAGE="$STAGE_TYPE $CI_JOB_NAME ERROR 🚫 $CI_PROJECT_URL/pipelines"
fi

curl -X POST "https://api.telegram.org/bot$BOT_TOKEN/sendMessage" -d chat_id=$CHAT_ID -d text="$MESSAGE"

```
* Добавление в *.gitlab-ci.yml* :
```
  after_script:
    - bash src/tg_scrypt.sh CI

```


![alt text](images/image-18.png)