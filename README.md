# RED Juggernaut

[Русский](#русский) · [English](#english)

**[Скачать / Download RED-Juggernaut.zip](https://github.com/XlEB4104/RED-Juggernaut/releases/latest/download/RED-Juggernaut.zip)** · v2.7.3 · Standard Procedures 1.0.10

## Русский

[Полная инструкция и 137 классов охотников](README-RU.txt) · [Исходники (ZIP)](https://github.com/XlEB4104/RED-Juggernaut/archive/refs/heads/main.zip) · [Все версии](https://github.com/XlEB4104/RED-Juggernaut/releases)

**Установка нужна только хосту.** Остальные игроки могут подключиться без мода. Это режим для игрового лобби, а не отдельный выделенный сервер.

### Как играть

Охотники побеждают, если убьют босса или продержатся до конца раунда. Задача джаггернаута — устранить всех охотников. В режиме **Twins** хост задаёт запас HP основного босса, а у второго всегда **200 HP**. Если один из них погибает, второй продолжает бой.

- **До 32 мест**, включая хоста. В меню создания лобби можно выбрать меньше.
- **137 классов охотников**. Каждый охотник выбирает из четырёх личных карточек. В режиме Classic без ручного выбора колода проходит полный цикл за 35 раундов.
- **34 класса босса**. Например, Phoenix один раз переживает смертельную потерю HP, а Collector зарабатывает щит за убийства.
- **1000, 1250, 1500 или 2000 HP**. Персональная шкала, предупреждения на 50%, 25% и 10%, настраиваемая тряска камеры.

### Журнал попаданий в 2.7.3

F7 → HitLog — личная лента хоста и user://Juggernaut/hitlog.log (JSON Lines). Время, ID и ники атакующего и цели, ID отправителя события отдельно, часть тела, тип урона, оружие по связанному предмету и расстояние от атакующего до места попадания на момент обработки, если известны. Прочерк означает отсутствие данных. Для босса показана потеря HP после щитов и ограничений, для охотника — потеря крови. Запрошенный урон хранится отдельно. События без подтверждённой потери не попадают в статистику.

Голубым отмечена голова, оранжевым — попадания по трём и более разным целям за скользящую секунду. Доля попаданий в голову считается для атакующего с начала раунда по зарегистрированным попаданиям с положительным уроном без самоповреждения. Счётчики в строке относятся к моменту события. Серия — повод проверить журнал, не доказательство нарушения. Идентификатор источника урона может отличаться от отправителя события.

Выбери строку и нажми «По стрелку» или ищи по нику, ID, оружию и части тела. Кнопка «Серии» показывает только отмеченные события. На экране последние 250 записей. «Очистить экран» не удаляет файл. Запись можно выключить отдельно от AC 225 и журнала травм. Логи доступны через «Папка логов»; при ротации сохраняется одна копия .1.

### Флаги и журнал травм в 2.7.2

F7 → Флаги. Локальная версия 2.7.3 включает только пассивные проверки Anti-Cheat for Hosts 0.9.3 (hakodev, https://www.nexusmods.com/standardprocedures/mods/225). Проверяются, в частности, урон, импульс, полномочия хоста, владение предметами, выбор карты и команды. Не устанавливайте одновременно отдельный mods/AntiCheat/mod.gd: он сам применяет санкции. Эта панель не блокирует действия, не кикает, не банит и не пишет в чат. Штатная проверка игры остаётся без изменений.

У хоста две независимые ленты, поиск по имени, ID или описанию и кнопка «Открыть папку логов». Флаги — user://Juggernaut/ac225.log, травмы — user://Juggernaut/injuries.log. Формат JSON Lines, время компьютера хоста, ID в виде строк, до 200 последних записей на экране в каждой ленте. После 2 МиБ остаётся одна предыдущая копия .1. Очистка экрана не стирает файлы. Каждый переключатель управляет и сбором, и записью своей ленты.

«Отрывы» — фактическая потеря руки, ноги или головы на стороне хоста. Запрос сам по себе травмой не считается. Отправитель игрового события не обязательно нападавший. Близкий по времени удар отмечается отдельно и не доказывает вину. Если источник неизвестен или неоднозначен, ID отправителя равен 0. Травмы от механик режима помечаются отдельно. «СЕРИЯ» означает связь одного отправителя с тремя или более разными пострадавшими за 3 секунды, а не доказательство использования silent aim.

### Личные карты в 2.7.1

По умолчанию у каждого охотника своя случайная четвёрка. Номер слота относится только к твоей раздаче: если двое выбрали первую карту, они получат каждый свой класс и его способности. Отдельные классы у разных игроков могут совпасть. Next Hunter Card закрепляет первую карту для всех на одну раздачу, остальные три остаются личными. При позднем входе в начавшийся бой класс выбирается автоматически из личной четвёрки.

F7 → Карты → Личные карты охотников / Personal cards: выключи для общей четвёрки. Изменение вступает в силу при следующей раздаче. Параметр сохраняется в личных профилях. Встроенные пресеты включают личную раздачу.

### Двуязычные карточки в 2.6.5

На карточках всех 137 охотников и 34 боссов сначала идёт описание на русском, а под ним — оригинал на английском. В F7 наведи курсор на класс в списке Next Hunter Card или Next Juggernaut Class, чтобы прочитать обе версии. Названия классов не изменились.

### Редкость охотников в 2.6.4

В **F7 → Class rarity** выбери режим раздачи. По умолчанию включён **Standard**. Шансы в таблице указаны для одной случайной карточки, а не для всей четвёрки или конкретного охотника. Сначала определяется редкость, затем класс из этой категории.

| Редкость | Цвет | Классов | Standard | Boosted | Party |
| --- | --- | ---: | ---: | ---: | ---: |
| Common | серая | 55 | 50% | 46% | 42% |
| Uncommon | зелёная | 33 | 28% | 27% | 25% |
| Rare | голубая | 25 | 15% | 17% | 18% |
| Epic | фиолетовая | 16 | 6% | 8% | 11% |
| Legendary | золотая | 8 | 1% | 2% | 4% |

**Legendary:** Hobo, Jack in the Box, Human Airbag, Squat Doctor, Crouch Rocket, Organ Donor, Smoke Will, Double Propane.

Цвет и подпись в описании показывают редкость. Она не меняет снаряжение, здоровье или способности. В каждой четвёрке разные классы. Случайные карты предыдущего раунда не повторяются в следующем. Хост может закрепить любой класс первым через **Next Hunter Card**, даже если он только что выпадал.

**Classic** возвращает равномерную колоду без цветовых меток на карточках. Режим сохраняется и применяется со следующей раздачи. Выбор босса и частота событий не меняются.

### Редкие события в 2.6.3

За раунд может появиться один предмет на свободной точке карты: бинт, пиво или противогаз. Подбирать его необязательно. Мод не меняет здоровье, управление, оружие и положение игроков. События не влияют на способности классов и обычную раздачу снаряжения.

В F7 → Rare events выбери Off, 10%, 20% (по умолчанию) или 30%. Шанс проверяется один раз в начале раунда. После удачного события следующий раунд пропускается. Off сразу отменяет запланированное событие, но не удаляет уже появившийся предмет. Остальные изменения частоты действуют со следующего раунда.

Предмет появляется через 90–150 секунд после начала боя, только если до конца больше 90 секунд и не начался Last Stand. Если нет свободной точки минимум в 8 м от игроков, событие пропускается. При включённой ленте новостей короткая подсказка может заменить одну обычную новость. Отдельного объявления нет.

F7 → Event pickup: Random (по умолчанию), Bandage, Beer или Gas mask. Оба параметра сохраняются между запусками. Смена предмета не увеличивает шанс события.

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

F7 открывает восемь вкладок. Все 27 ползунков и переключатели личных карт и фоновых новостей сохраняются автоматически. «Далее» означает, что настройка вступит в силу при следующем запуске соответствующего этапа, а не перезапустит текущий бой.

- Матч: длительность раунда, победы, выбор класса (30/60/90/120 с), пауза после готовности (1/4/8 с или полный таймер), финальный экран (6/12/20/30 с), поздний вход (выкл./60/120/180 с). В Last Stand вход всегда закрыт. Выбор босса: случайный с возможными повторами, с учётом ожидания (по умолчанию), очередь по самому долгому ожиданию или случайный без повтора. При равном ожидании решает жребий. Назначение хоста важнее очереди.
- Босс: базовые HP, броня, шлем, ускорение, удар спартанца и урон зомби. Auto HP добавляет 0/25/50/75 HP за каждого живого охотника сверх четырёх на старте боя. Максимум 3500 HP. Пример: 1000 базовых HP, +50 и 12 охотников дают 1400 HP. Поздний вход и изменение ползунка не меняют текущие HP. Второй Twins всегда получает 200 HP. Возврат шлема: выкл./45/60/90 с.
- Припасы: оружие на старте (0/2/4/6), точки лечения (0/4/6/8, по два предмета) и запасные магазины (0–3 на оружие). Comeback один раз выдаёт стимулятор и бинт, когда осталось не больше 1/4, 1/3 или 1/2 отряда, если на старте было от трёх охотников. Можно отключить. Last Stand: вручную или за 30/60/90 с до конца, с 1/3/4/5 магазинами. Здесь же настраиваются редкие события.
- Карты: выбор класса босса и первой карты охотника, редкость, индикация HP, тряска камеры и лента новостей. Интервал фоновых заголовков — 6/12/30/60 с.
- Профили: Стандарт, Блиц, Выживание и Вечеринка. Выбери и нажми «Применить». Пресет заменяет текущие настройки. Перед этим можно записать свои в один из трёх слотов. Замена занятого слота требует двух нажатий за 5 с. Сброс не удаляет слоты. Счёт, имена игроков и разовые назначения в профиль не записываются.
- Хост: прежние действия с игроками и раундом, ручной Last Stand, эффекты и одиночные проверки.

| Настройка | Что делает |
| --- | --- |
| Next Juggernaut Class | Задаёт класс босса на следующий раунд |
| Next Hunter Card | Гарантирует одну из четырёх карточек, но не заставляет игроков её выбирать |
| Boss HP | Задаёт запас здоровья со следующего раунда |
| HP feedback | Переключает чат, шкалу и числовой индикатор |
| Class rarity | Режим раздачи карточек охотников |
| Rare events | Вероятность находки за раунд или отключение событий |
| Event pickup | Какой предмет может появиться |
| Hit shake | Меняет силу тряски камеры при попадании |

Шкала использует уведомления о деньгах. Знак валюты возле изменения HP добавляет игра, баланс не меняется. Локальные травмы, например при падении, могут привести к смерти раньше, чем закончится запас HP мода.

### Проверка и удаление

Версия 2.7.3 проверена офлайн в двух конфигурациях загрузки, включая крепление баллонов в обеих руках. Лимит в меню и распределение мест проверены на тестовых данных, а не в матче с 32 реальными участниками.

Для удаления закрой игру и восстанови резервные копии. Если устанавливал мод с нуля, удали его папку и только две добавленные строки из `override.cfg`.

### Авторы

- **Оригинал:** [Juggernaut - Modded Gamemode](https://www.nexusmods.com/standardprocedures/mods/22) — **RED** (на Nexus Mods — **REDprocedure**).
- **Неофициальную версию Host HP** поддерживает [XlEB4104](https://github.com/XlEB4104).
- **[ArVi (UndefinedSignal)](https://github.com/UndefinedSignal)** — разработка Host HP 2.x, системы здоровья джаггернаута, визуальной обратной связи при получении урона, индикатора HP, системы MVP и общей статистики раунда (до версии 2.4 включительно).

Спасибо RED за оригинальный режим, его механику и исходный код. Условия автора приведены в разделе **Permissions and credits** на [странице оригинала](https://www.nexusmods.com/standardprocedures/mods/22). Указание авторства не заменяет разрешения на изменение и распространение мода.

[К началу / Back to top](#red-juggernaut)

---

## English

[Full guide and all 137 hunter classes](README-EN.txt) · [Source code (ZIP)](https://github.com/XlEB4104/RED-Juggernaut/archive/refs/heads/main.zip) · [All releases](https://github.com/XlEB4104/RED-Juggernaut/releases)

**Only the lobby host needs to install the mod.** Other players can join with the unmodified game. This is a lobby game mode, not a standalone dedicated server.

### How to play

Hunters win by taking down the Juggernaut or surviving until time runs out. The Juggernaut wins by eliminating all hunters. With **The Twins**, the host sets the main boss’s HP, and the second boss always has **200 HP**. When one Twin dies, the other keeps fighting.

- **Up to 32 players**, including the host. Choose a lower limit when creating the lobby.
- **137 hunter classes.** Each hunter chooses from four personal cards. In Classic mode without manual picks, it takes 35 rounds to see every card.
- **34 boss classes.** The Phoenix can survive a lethal hit once per round. The Collector earns a shield for each kill.
- **1000, 1250, 1500 or 2000 HP.** Each boss has a private HP display, optional alerts at 50%, 25% and 10%, and adjustable camera shake.

### HitLog in 2.7.3

F7 → HitLog is a private host view and JSON Lines file at user://Juggernaut/hitlog.log. The event stores time, attacker and victim names and IDs, sender ID separately, body part, damage type, weapon if linked, and distance from attacker to hit bone at processing time when available. A dash means unknown. Actual damage is net boss HP loss after shields and caps or hunter blood loss, not the requested value. Unconfirmed loss is excluded from statistics.

Blue marks head hits. Orange marks at least three distinct targets in a rolling second. Headshot percentage is per attacker over recorded positive-damage hits this round, excluding self-damage. Counters reflect the time of each event. A series is not proof of cheating. Reported attacker and message sender may differ.

Select a row and press По стрелку for an exact attacker filter or search by name, ID, weapon or body part. Серии filters marked rows. The view holds the latest 250 entries. Clearing it leaves the file intact. Toggle recording independently from AC225 and the injury feed. Папка логов opens the folder. Rotation retains one .1 backup.

### Host flags and injury feed in 2.7.2

F7 → Флаги. This local 2.7.3 build integrates only passive checks from Anti-Cheat for Hosts 0.9.3 (hakodev, https://www.nexusmods.com/standardprocedures/mods/225), including damage, impulses, host authority, item ownership, kit and team selection. Do not run the standalone mods/AntiCheat/mod.gd alongside this version: it enforces its own policy. The panel does not kick, ban, block or announce. Native game validation remains in place.

The host can search by name, ID or description, switch the two streams on/off independently, or open the logs folder. Flags: user://Juggernaut/ac225.log. Injuries: user://Juggernaut/injuries.log. JSON Lines, local host time, IDs stored as strings. The UI retains 200 entries per stream. One .1 backup after 2 MiB. Clearing a view does not delete files.

Отрывы records a confirmed loss of an arm, leg or head, not a request alone. The event sender is not necessarily the attacker. Recent hits are hints, not proof. Unknown or conflicting sources use ID 0. Scripted injuries are labelled separately. СЕРИЯ means the same sender was associated with at least three distinct victims in three seconds. This does not identify silent aim.

### Personal cards in 2.7.1

Each hunter gets a personal draw of four random cards by default. Slot numbers refer to your own hand: two players picking slot one get their own classes and abilities. Individual classes may overlap across players. Next Hunter Card pins the first card for everyone for one deal; the other three remain personal. Joining combat late assigns a random class from your own hand.

F7 → Карты / Cards → Personal cards: turn off to share one hand. Changes take effect on the next deal. Personal profile slots save this setting. Built-in presets enable personal cards.

### Bilingual cards in 2.6.5

All 137 hunter and 34 boss cards show the Russian description above the original English text. In F7, hover over a class in Next Hunter Card or Next Juggernaut Class to read both versions. Class names are unchanged.

### Hunter rarity in 2.6.4

Choose a draw mode in **F7 → Class rarity**. **Standard** is the default. The table shows the odds for one random slot, not the whole set of four or a specific hunter. The game draws a rarity first, then a class from that tier.

| Rarity | Color | Classes | Standard | Boosted | Party |
| --- | --- | ---: | ---: | ---: | ---: |
| Common | gray | 55 | 50% | 46% | 42% |
| Uncommon | green | 33 | 28% | 27% | 25% |
| Rare | blue | 25 | 15% | 17% | 18% |
| Epic | purple | 16 | 6% | 8% | 11% |
| Legendary | gold | 8 | 1% | 2% | 4% |

**Legendary:** Hobo, Jack in the Box, Human Airbag, Squat Doctor, Crouch Rocket, Organ Donor, Smoke Will, Double Propane.

Each card has a color and a rarity label in its description. Rarity does not change equipment, health or abilities. All four classes are distinct. Random draws exclude the previous round’s cards. The host can still pin any class in the first slot via **Next Hunter Card**, even if it just appeared.

**Classic** restores the equal-frequency deck and card colors without rarity labels. The setting is saved and takes effect on the next deal. Boss selection and event frequency are unchanged.

### Rare events in 2.6.3

At most one item can appear at a clear spot on the map: a bandage, a beer or a gas mask. Picking it up is optional. The event does not change anyone’s health, controls, weapons or position. Class abilities and normal supply drops are unchanged.

Set F7 → Rare events to Off, 10%, 20% (default) or 30%. The host rolls once at round start. After a successful drop, the next round is skipped. Off immediately cancels a pending drop without removing an existing pickup. Other frequency changes apply next round.

The drop is scheduled 90–150 seconds into combat. It requires more than 90 seconds left and cannot trigger during Last Stand. If no clear spot is available at least 8 m from players, the event is skipped. When the news ticker is enabled, a short hint may replace one regular headline. There is no extra announcement.

F7 → Event pickup: Random (default), Bandage, Beer or Gas mask. Both settings persist between sessions. Changing the pickup does not increase the chance of an event.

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

F7 opens eight tabs. All 27 sliders and both the Personal cards and filler headlines toggles are saved automatically. “Далее” means that the change applies when the relevant phase next starts, without restarting the current fight.

- Матч / Match: round length, wins, kit selection (30/60/90/120 s), all-ready delay (1/4/8 s or full timer), final screen (6/12/20/30 s), late join (off/60/120/180 s). Last Stand always closes late join. Boss rotation: unrestricted random, weighted by rounds waited (default), longest wait with random ties, or random without an immediate repeat. Host assignments take priority.
- Босс / Boss: base HP, armour, helmet, speed, Spartan kick and zombie damage. Auto HP adds 0/25/50/75 HP per living hunter beyond four at combat start, capped at 3500. Example: 1000 base HP, +50 and 12 hunters give 1400 HP. Late joins and slider changes cannot change an active HP pool. The second Twin always gets 200 HP. Helmet return: off/45/60/90 s.
- Припасы / Supplies: starting guns (0/2/4/6), medical piles (0/4/6/8, two items per pile), magazines (0–3 per gun). Comeback gives a stimulant and a bandage once at 1/4, 1/3 or 1/2 survivors if at least three hunters started, or can be switched off. Last Stand: manual or 30/60/90 s before timeout with 1/3/4/5 spare magazines. Rare event controls are here too.
- Карты / Cards: next boss class and hunter card, rarity, HP feedback, camera shake and news. Filler intervals: 6/12/30/60 s.
- Профили / Profiles: Стандарт (Default), Блиц (Blitz), Выживание (Survival), Вечеринка (Party). Select and press Применить (Apply) to replace current settings. Записать (Save) or Загрузить (Load) one of three personal slots. Press Save twice within 5 s to overwrite. Reset keeps saved slots. Scores, players and one-shot assignments are excluded.
- Хост / Host: existing player and round actions, manual Last Stand, effects and solo testing.

| Setting | Effect |
| --- | --- |
| Next Juggernaut Class | Sets the boss class for the next round. |
| Next Hunter Card | Pins one of the four cards without forcing anyone to pick it. |
| Boss HP | Sets the main boss’s HP starting next round. |
| HP feedback | Switches between chat, a health bar and numerical HP. |
| Class rarity | Choose how hunter cards are drawn. |
| Rare events | Set the chance per round or turn events off. |
| Event pickup | Choose which item can appear. |
| Hit shake | Adjusts camera shake on impact. |

The HP display uses the game’s money notifications. The game adds a currency symbol to HP changes, but your balance stays the same. Local injuries, such as fall damage, can kill a character before the mod’s HP reaches zero.

### Testing and removal

Version 2.7.3 was tested offline with two loader configurations, including a check that each hand holds a separate tank. Tests covered the player limit and spawn allocation with test data, not a live match with 32 players.

To uninstall, close the game and restore your backups. For a fresh installation, remove `mods/Juggernaut` and only the two entries you added to `override.cfg`.

### Credits

- **Original mod:** [Juggernaut - Modded Gamemode](https://www.nexusmods.com/standardprocedures/mods/22) by **RED** (Nexus Mods: **REDprocedure**).
- **Unofficial Host HP edition:** maintained by [XlEB4104](https://github.com/XlEB4104).
- **[ArVi (UndefinedSignal)](https://github.com/UndefinedSignal)** — Host HP 2.x development, Juggernaut health system, visual damage feedback, HP indicator, MVP system and shared round statistics (through version 2.4).

Thank you to RED for creating the original game mode, its mechanics and the code this edition builds on. See **Permissions and credits** on the [original mod page](https://www.nexusmods.com/standardprocedures/mods/22) for the author’s terms. Attribution does not replace permission to modify or redistribute the mod.

[Back to top / К началу](#red-juggernaut)
