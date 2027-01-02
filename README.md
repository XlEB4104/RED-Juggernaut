# RED Juggernaut

[Русский](#русский) · [English](#english)

**[Скачать / Download RED-Juggernaut.zip](https://github.com/XlEB4104/RED-Juggernaut/releases/latest/download/RED-Juggernaut.zip)** · v2.6.2 · Standard Procedures 1.0.10

## Русский

[Полная инструкция и 137 классов охотников](README-RU.txt) · [Исходники (ZIP)](https://github.com/XlEB4104/RED-Juggernaut/archive/refs/heads/main.zip) · [Все версии](https://github.com/XlEB4104/RED-Juggernaut/releases)

**Установка нужна только хосту.** Остальные игроки могут подключиться без мода. Это режим для игрового лобби, а не отдельный выделенный сервер.

### Как играть

Охотники побеждают, если убьют босса или продержатся до конца раунда. Задача джаггернаута — устранить всех охотников. В режиме **Twins** хост задаёт запас HP основного босса, а у второго всегда **200 HP**. Если один из них погибает, второй продолжает бой.

- **До 32 мест**, включая хоста. В меню создания лобби можно выбрать меньше.
- **137 классов охотников**. Каждый раунд все охотники видят одни и те же четыре карточки. Без ручного выбора колода проходит полный цикл за 35 раундов.
- **34 класса босса**. Например, Phoenix один раз переживает смертельную потерю HP, а Collector зарабатывает щит за убийства.
- **1000, 1250, 1500 или 2000 HP**. Персональная шкала, предупреждения на 50%, 25% и 10%, настраиваемая тряска камеры.

### Что нового в 2.6.2

**Double Propane** — охотник без оружия с баллоном пропана в каждой руке. Чтобы предложить его команде, выбери **F7 → Next Hunter Card → 137 Double Propane** до начала раунда. Брошенные баллоны не пополняются.

С версии 2.4 добавлены охотники с особыми механиками, новые боссы и отдельный запас здоровья второго Twins. Из выдачи охотникам убраны тяжёлые автоматы и оружие ближнего боя. Это не ограничивает подбор предметов на карте.

### Итоги раунда

После боя системное сообщение показывает время жизни, убийства и урон каждого босса. У Twins статистика раздельная. Для охотников таблица показывает фактически снятые HP, попадания и попадания в голову. **Hunter MVP** — лидер по урону и его доля в командном результате. При равном уроне учитываются попадания в голову, затем очерёдность достижения результата.

Урон по щиту Collector и урон сверх оставшихся HP не засчитываются. Срабатывание Phoenix учитывается до расчёта очков. Данные сохраняются до конца раунда, даже если охотник вышел. В больших лобби часть таблицы может не поместиться на экране.

### Установка на хосте

В установочном архиве `RED-Juggernaut.zip` папка `mods` лежит в корне. Если скачаны исходники через Code → Download ZIP, сначала открой `RED-Juggernaut-main`. При обновлении замени всю папку `mods/Juggernaut`, включая `host_network.gd`.

1. Закрой игру. В Steam открой папку с `Standard_Procedures.exe`.
2. Сохрани резервные копии `override.cfg` и старой папки `mods/Juggernaut` вне игры.
3. Из распакованной папки скопируй `mods/Juggernaut` в папку `mods`, заменив старую версию целиком. Остальные моды не трогай.
4. Если `override.cfg` нет, скопируй его из ZIP рядом с EXE. Если он уже есть, **не заменяй файл**. Проверь, что в единственной секции `[autoload]` присутствуют эти строки без дублей:

    ```ini
    [autoload]
    Network="*res://mods/Juggernaut/host_network.gd"
    JuggernautMod="*res://mods/Juggernaut/juggernaut_loader.gd"
    ```

    Если другой мод уже назначил собственный `Network`, не перезаписывай его: два расширения требуют совместной адаптации.

5. Создай **Modded Lobby**, выставь `Player Limit`, затем включи **Team Deathmatch → Gamemode Settings → Juggernaut Mode**.

### Меню хоста · F7

| Настройка | Что делает |
| --- | --- |
| Next Juggernaut Class | Задаёт класс босса на следующий раунд |
| Next Hunter Card | Гарантирует одну из четырёх карточек, но не заставляет игроков её выбирать |
| Boss HP | Задаёт запас здоровья со следующего раунда |
| HP feedback | Переключает чат, шкалу и числовой индикатор |
| Hit shake | Меняет силу тряски камеры при попадании |

Шкала использует уведомления о деньгах. Знак валюты возле изменения HP добавляет игра, баланс не меняется. Локальные травмы, например при падении, могут привести к смерти раньше, чем закончится запас HP мода.

### Проверка и удаление

Версия 2.6.2 проверена офлайн в двух конфигурациях загрузки, включая крепление баллонов в обеих руках. Лимит в меню и распределение мест проверены на тестовых данных, а не в матче с 32 реальными участниками.

Для удаления закрой игру и восстанови резервные копии. Если устанавливал мод с нуля, удали его папку и только две добавленные строки из `override.cfg`.

### Авторы

- **Оригинал:** [Juggernaut - Modded Gamemode](https://www.nexusmods.com/standardprocedures/mods/22) — **RED** (на Nexus Mods — **REDprocedure**).
- **Неофициальную версию Host HP** поддерживает [XlEB4104](https://github.com/XlEB4104).

Спасибо RED за оригинальный режим, его механику и исходный код. Условия автора приведены в разделе **Permissions and credits** на [странице оригинала](https://www.nexusmods.com/standardprocedures/mods/22). Указание авторства не заменяет разрешения на изменение и распространение мода.

[К началу / Back to top](#red-juggernaut)

---

## English

[Full guide and all 137 hunter classes](README-EN.txt) · [Source code (ZIP)](https://github.com/XlEB4104/RED-Juggernaut/archive/refs/heads/main.zip) · [All releases](https://github.com/XlEB4104/RED-Juggernaut/releases)

**Only the lobby host needs to install the mod.** Other players can join with the unmodified game. This is a lobby game mode, not a standalone dedicated server.

### How to play

Hunters win by taking down the Juggernaut or surviving until time runs out. The Juggernaut wins by eliminating all hunters. With **The Twins**, the host sets the main boss’s HP, and the second boss always has **200 HP**. When one Twin dies, the other keeps fighting.

- **Up to 32 players**, including the host. Choose a lower limit when creating the lobby.
- **137 hunter classes.** All hunters choose from the same four cards each round. Without manual picks, it takes 35 rounds to see every card.
- **34 boss classes.** The Phoenix can survive a lethal hit once per round. The Collector earns a shield for each kill.
- **1000, 1250, 1500 or 2000 HP.** Each boss has a private HP display, optional alerts at 50%, 25% and 10%, and adjustable camera shake.

### What’s new in 2.6.2

**Double Propane** starts without a weapon, holding a propane tank in each hand. To offer this card to hunters, select **F7 → Next Hunter Card → 137 Double Propane** before the next round. Dropped tanks are not replaced.

Since 2.4, the mod has added hunters with unique abilities, new bosses and a separate HP cap for the second Twin. The mod no longer gives hunters heavy automatic rifles or melee weapons. They can still pick up items on the map.

### Round results

At the end of the round, a system message shows survival time, kills and damage for each boss. The Twins have separate stats. Hunters see actual HP removed, hits and headshots. **Hunter MVP** shows the top damage dealer and their share of team damage. Ties go to the hunter with more headshots, then to whoever reached the score first.

Damage absorbed by The Collector’s shield and damage beyond the boss’s remaining HP do not count. The score accounts for The Phoenix’s survival ability before awarding damage. Players who leave keep their score until the round ends. In large lobbies, the table may not fit on screen.

### Host installation

The release archive `RED-Juggernaut.zip` has a `mods` folder at its root. If you used **Code → Download ZIP**, open `RED-Juggernaut-main` first. When updating, replace the entire `mods/Juggernaut` folder, including `host_network.gd`.

1. Close the game. In Steam, open the folder containing `Standard_Procedures.exe`.
2. Back up `override.cfg` and the old `mods/Juggernaut` folder outside the game directory.
3. Copy the extracted `Juggernaut` folder into `mods`, replacing the previous version. Leave other mods alone.
4. If there is no `override.cfg`, copy it from the ZIP next to the executable. If one already exists, **do not overwrite it**. Make sure there is only one `[autoload]` section and each entry below appears exactly once:

    ```ini
    [autoload]
    Network="*res://mods/Juggernaut/host_network.gd"
    JuggernautMod="*res://mods/Juggernaut/juggernaut_loader.gd"
    ```

    If another mod already overrides `Network`, do not overwrite that entry. The two extensions need to be adapted to work together.

5. Create a **Modded Lobby**, set `Player Limit`, then enable **Team Deathmatch → Gamemode Settings → Juggernaut Mode**.

### Host menu · F7

| Setting | Effect |
| --- | --- |
| Next Juggernaut Class | Sets the boss class for the next round. |
| Next Hunter Card | Pins one of the four cards without forcing anyone to pick it. |
| Boss HP | Sets the main boss’s HP starting next round. |
| HP feedback | Switches between chat, a health bar and numerical HP. |
| Hit shake | Adjusts camera shake on impact. |

The HP display uses the game’s money notifications. The game adds a currency symbol to HP changes, but your balance stays the same. Local injuries, such as fall damage, can kill a character before the mod’s HP reaches zero.

### Testing and removal

Version 2.6.2 was tested offline with two loader configurations, including a check that each hand holds a separate tank. Tests covered the player limit and spawn allocation with test data, not a live match with 32 players.

To uninstall, close the game and restore your backups. For a fresh installation, remove `mods/Juggernaut` and only the two entries you added to `override.cfg`.

### Credits

- **Original mod:** [Juggernaut - Modded Gamemode](https://www.nexusmods.com/standardprocedures/mods/22) by **RED** (Nexus Mods: **REDprocedure**).
- **Unofficial Host HP edition:** maintained by [XlEB4104](https://github.com/XlEB4104).

Thank you to RED for creating the original game mode, its mechanics and the code this edition builds on. See **Permissions and credits** on the [original mod page](https://www.nexusmods.com/standardprocedures/mods/22) for the author’s terms. Attribution does not replace permission to modify or redistribute the mod.

[Back to top / К началу](#red-juggernaut)
