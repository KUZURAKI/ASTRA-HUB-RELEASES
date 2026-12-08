<div align="center">

# ASTRA HUB

**Настольное приложение с модулями по выбору**

![Tauri](https://img.shields.io/badge/Tauri_2-24C8D8?style=for-the-badge&logo=tauri&logoColor=white)
![Rust](https://img.shields.io/badge/Rust-000000?style=for-the-badge&logo=rust&logoColor=white)
![React](https://img.shields.io/badge/React_19-20232A?style=for-the-badge&logo=react&logoColor=61DAFB)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=for-the-badge&logo=typescript&logoColor=white)
![Xray](https://img.shields.io/badge/Xray-000000?style=for-the-badge&logo=v2ray&logoColor=white)

![Windows](https://img.shields.io/badge/Windows-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![macOS](https://img.shields.io/badge/macOS-000000?style=for-the-badge&logo=apple&logoColor=white)

[Установка](#установка) · [Возможности](#возможности) · [Интерфейс](#интерфейс) · [Последний релиз](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest)

</div>

## Установка

Выберите модули и скачайте пакет для своей системы. Стартовый экран и настройки входят в каждый пакет. Agent отображается в меню как **Codex**. Запрет доступен на Windows.

| Набор | macOS | Windows |
| --- | --- | --- |
| Стартовый экран и настройки | [ZIP](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-base-macos.zip) | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-base-windows-setup.exe) |
| VPN | [ZIP](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-vpn-macos.zip) | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-vpn-windows-setup.exe) |
| Agent | [ZIP](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-macos.zip) | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-windows-setup.exe) |
| VPN и Agent | [ZIP](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-vpn-macos.zip) | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-vpn-windows-setup.exe) |
| Запрет | — | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-zapret-windows-setup.exe) |
| VPN и Запрет | — | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-vpn-zapret-windows-setup.exe) |
| Запрет и Agent | — | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-zapret-windows-setup.exe) |
| VPN, Запрет и Agent | — | [EXE](https://github.com/KUZURAKI/ASTRA-HUB-RELEASES/releases/latest/download/ASTRA-HUB-agent-vpn-zapret-windows-setup.exe) |

Чтобы составить ссылку вручную, подставьте набор в имя файла `ASTRA-HUB-<набор>-macos.zip` или `ASTRA-HUB-<набор>-windows-setup.exe`. Используйте `agent`, `vpn`, `zapret` в алфавитном порядке через дефис. Пакет со стартовым экраном называется `base`. На macOS распакуйте ZIP и переместите `ASTRA HUB.app` в «Программы». На Windows запустите скачанный EXE.

### Установка из терминала

Установочный скрипт скачивает, устанавливает и запускает выбранный пакет. Без параметров ставится стартовый экран с настройками. Пример для VPN и Agent:

**macOS** · Терминал

```bash
curl -fsSL https://raw.githubusercontent.com/KUZURAKI/ASTRA-HUB-RELEASES/main/install.sh | sh -s -- --modules=vpn,agent
```

**Windows** · PowerShell

```powershell
$env:ASTRA_MODULES = "vpn,agent"
irm https://raw.githubusercontent.com/KUZURAKI/ASTRA-HUB-RELEASES/main/install.ps1 | iex
Remove-Item Env:ASTRA_MODULES
```

Чтобы добавить модуль, повторите установку со всем нужным набором, включая уже установленные модули. Приложение переустановится с выбранными модулями и сохранит настройки и данные.

### Обновление и удаление

Для удаления отдельного модуля откройте **Настройки → Модули**. Приложение перезапустится и очистит локальные загрузки и настройки модуля. Чтобы убрать его код из пакета, установите сборку с новым списком модулей.

Для обновления повторите установку с тем же списком модулей. Пользовательские данные и настройки сохраняются. На macOS скрипт заменит приложение в папке предыдущей установки.

Чтобы удалить приложение, на macOS переместите `ASTRA HUB.app` из «Программ» или `~/Applications` в корзину. На Windows откройте «Параметры» → «Приложения» → «ASTRA HUB» → «Удалить».

## Возможности

| Раздел | Что доступно | Системы |
| --- | --- | --- |
| **VPN** | Импорт подписок и ссылок VLESS, VMess, Trojan, Shadowsocks и Hysteria2. Proxy и TUN, избранное, пинг и обновление всех подписок или одной. Видимый срок действия подписки, если поставщик передаёт его. Исключения для сайтов и для приложений на Windows. Ядро Xray скачивается при первом запуске приложения с модулем VPN. | Windows и macOS |
| **Запрет** | Выбор и запуск сценария, избранное, обновление Zapret и таймер работы. | Windows |
| **Agent (Codex)** | Чат с вложениями и выбором модели. Загрузка сохранённой на сервере ASTRA HUB истории требует ключа доступа. | Windows и macOS |
| **Настройки** | Светлая и тёмная темы, стандартный и стеклянный режимы, отдельный выбор фона и палитры. Меню можно перенести из шапки в левую панель. Таймеры VPN и Запрета можно показать в шапке, в панели или в обоих местах. | Windows и macOS |

VPN и Запрет могут работать без регистрации, ключа доступа и сервера ASTRA HUB.

### Первое подключение к VPN

Скопируйте ссылку или подписку и нажмите «Новый сервер» в разделе VPN. Выберите сервер из списка и нажмите на глобус. Чтобы видеть время подключения в шапке с любой страницы, включите «Статусы в меню» в настройках и выберите «Шапка» или «Везде».

### Первый запуск Agent

Откройте «Codex» в группе «Автоматизация». Приложение использует установленный Codex или скачает официальный пакет при первом запуске. Воспользуйтесь существующей сессией или войдите в аккаунт OpenAI, затем выберите модель и начните чат.

## Интерфейс

<table>
  <tr>
    <td><a href="screenshots/vpn.webp"><img src="screenshots/vpn.webp" alt="Активное VPN-подключение, список серверов и глобус"></a></td>
    <td><a href="screenshots/zapret.webp"><img src="screenshots/zapret.webp" alt="Запрет в Windows, список сценариев и статус запуска"></a></td>
  </tr>
</table>

На рендерах показаны демонстрационные подключения и сценарии.

<div align="center">

Сделано **ZEDKODEX**

</div>
