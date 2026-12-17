# Vexel VPN

Vexel создаётся из исходников AmneziaVPN по лицензии GPL-3.0. Базовая ревизия указана в `git rev-parse HEAD`. Локальные изменения видны через `git diff`.

В Vexel 0.2.0 установка нового сервера из Linux-клиента использует VexelWG. Клиент и сервер начинают обмен ключами с идентификатора `VexelWG v1`. Туннель использует существующие криптографические примитивы и формат пакетов, включая параметры заголовков. Профиль с меткой `# VexelWG = 1` рассчитан на сервер VexelWG. Профили без метки открываются в режиме совместимости.

Чтобы собрать Linux-версию, нужны Qt 6.10.1 (qtremoteobjects, qt5compat, qtshadertools, qthttpserver, qtwebsockets), Conan 2.28, CMake, Ninja, компилятор, `libsecret-1-dev` субмодули репозитория, Go 1.25 или новее, curl и unzip. Исходники и зависимости загружаются через Conan. При недоступности сервера бинарных пакетов Amnezia выключите его в Conan и задайте CMake `-DVEXEL_BUILD_FROM_SOURCE=ON`; это может занять значительное время.

Пример конфигурации:

```
git submodule update --init --recursive
conan profile detect --force
conan remote disable amnezia # если этот remote уже добавлен
cmake -S . -B build-vexel -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH="$QT_ROOT_PATH/gcc_64" -DCLIENT_APPLICATION_NAME=Vexel -DCLIENT_SERVICE_NAME=Vexel-service -DCLIENT_ORGANIZATION_NAME=Vexel -DCLIENT_APP_INSTANCE_NAME=VexelInstance -DCLIENT_ENABLE_APP_UPDATES=0 -DAMNEZIA_BUILD_TESTS=ON -DVEXEL_BUILD_FROM_SOURCE=ON
cmake --build build-vexel --parallel 4 --target AmneziaVPN AmneziaVPN-service
./packaging/build-deb.sh
```

Debian-пакет предусматривает отдельную systemd-службу, запускаемую от root; пароль администратора требуется при установке пакета, после чего управление туннелем идёт через службу. Сокеты службы доступны root и участникам системной группы `sudo` через каталог `/run/vexel-vpn`. Перед подключением отключите другие VPN-клиенты, использующие сетевые правила Amnezia.

Для установки VexelWG укажите адрес сервера Linux x86-64, SSH-порт, пользователя с правами администратора и пароль или ключ. Приложение загрузит движок и соберёт контейнер Docker. В разделе «Серверы» выберите «Поделиться», чтобы выдать отдельный профиль другому устройству с Vexel для Linux.

Для установки на Debian 13 и Parrot OS 7 (amd64) используйте `sudo apt install ./dist/vexel-vpn_0.2.1_amd64.deb` из корня Vexel. После установки откройте Vexel из меню приложений или командой `vexel`. SSH-данные нужны для управления сервером.

Настройки коммерческих сервисов Amnezia Free и Premium подставляются в официальной сборке через переменные CI. В локальном пакете эти значения не заданы.

## Windows x64

Установщик `dist/VexelVPN_0.2.1_windows_x64.exe` ставит клиент, службу `Vexel-service` и компоненты туннеля. Клиент запускается через ярлык **Vexel VPN** и запрашивает повышение прав при запуске. В клиент можно импортировать профиль VexelWG, созданный на Linux.

В подготовленной рабочей копии команда `./packaging/build-windows.sh` собирает установщик заново. Она использует Qt 6.10.1, Windows SDK, clang-cl и зависимости из `.build-deps/windows` в корне Vexel. Туннельный модуль на Go собирается скриптом `vexelwg/build-windows-tunnel.sh` из исходников указанной в нём версии.

## Android ARM64

Вариант Vexel для Android 11 и новее импортирует конфигурации VexelWG v1 и использует системный VPN-сервис Android. Для установки VexelWG на сервер из приложения нужен Linux x86-64 с доступом по SSH.

В подготовленной рабочей копии запустите `./packaging/build-android.sh`. Сборка использует JDK 17, Conan, Qt 6.10.3 для Linux и Android ARM64, Android SDK 36, Build Tools 36.0.0 и NDK 27.2.12479018. Скрипт `vexelwg/build-android-tunnel.sh` собирает библиотеку VexelWG для клиента. Подписанный пакет помещается в `dist/VexelVPN_0.2.1_android_arm64.apk`. Для обновлений APK используется тот же ключ подписи из `.build-deps/android/signing`.
