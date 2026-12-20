# robloxxxx_gameeee

Playable Roblox-версия игры с питомцами, интерфейсом, магазином, локациями, NPC-кражей и перерождениями.

## Готовый проект

Скачай `roblox/pet_game.rbxlx` и открой его в Roblox Studio через `File → Open from File`, затем нажми `Play`. Копировать код вручную не нужно.

## Возможности

- 500 питомцев с 7 редкостями и 10 баффами.
- Питомец выдаётся сразу, без ожидания.
- Кража питомцев у 6 NPC-домов: Grandma, God, Robber, Mummy, Cop, Alien.
- Баффы влияют на размер питомца и multiplier монет.
- Перерождения: отдай 10+ питомцев, получи souls и постоянный bonus к монетам.
- UI с монетами, souls, текущим питомцем и кнопками Shop, Locations, Rebirth, Donate.
- Магазин питомцев за монеты по редкости.
- Донат-шоп через стандартные покупки Roblox.
- Домики, NPC и питомцы собраны из цветных примитивов, без внешних текстур.

## Файлы

- `src/ReplicatedStorage/Pets.lua` — генерация 500 питомцев, редкостей и баффов.
- `src/ReplicatedStorage/GameConfig.lua` — монеты, локации, цены и ID донат-товаров.
- `src/ServerScriptService/PetServer.lua` — серверная логика, кража, магазин, перерождения и покупки.
- `src/StarterGui/ClientUI.lua` — интерфейс игры.
- `roblox/pet_game.rbxlx` — готовый проект для Studio.

## Запуск в Roblox Studio

1. Скачай `roblox/pet_game.rbxlx`.
2. Открой его через `File → Open from File`.
3. Нажми `Play`.
4. Используй UI или подойди к нужной локации и нажми `E`.

Игрок получает 1000 стартовых монет. Атрибуты `CurrentPet`, `PetCollection`, `PetsCollected`, `Souls` и `Rebirths` сохраняют результат в текущей сессии.

## Донат

В `GameConfig.lua` замени `ProductId = 0` на ID своих developer products Roblox. Пока ID не указаны, донат-шоп покажет предупреждение. Платежи обрабатывает Roblox.
