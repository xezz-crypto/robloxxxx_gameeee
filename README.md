# robloxxxx_gameeee

Прототип Roblox-игры с питомцами, интерфейсом, магазином, локациями и донат-шопом.

## Готовый проект

Скачай `roblox/pet_game.rbxlx` и открой его в Roblox Studio через `File → Open from File`, затем нажми `Play`. Копировать код вручную не нужно.

## Возможности

- Питомец выдаётся сразу по `E` на станции `PetStation`, без ожидания.
- Питомец следует за игроком.
- UI показывает монеты и текущего питомца, с кнопками `Shop`, `Locations` и `Donate`.
- Магазин питомцев за игровые монеты.
- Локации `Spawn`, `Pet Station`, `Shop` и `Donate` с телепортацией через UI.
- Донат-шоп через стандартные покупки Roblox.

## Файлы

- `src/ReplicatedStorage/Pets.lua` — каталог питомцев, редкости и веса выпадения.
- `src/ReplicatedStorage/GameConfig.lua` — монеты, локации, цены и ID донат-товаров.
- `src/ServerScriptService/PetServer.lua` — серверная логика, локации, магазин и покупки.
- `src/StarterGui/ClientUI.lua` — интерфейс игры.

## Запуск в Roblox Studio

1. Создай проект с шаблоном `Baseplate`.
2. В `ReplicatedStorage` создай ModuleScript `Pets` и вставь код из `src/ReplicatedStorage/Pets.lua`.
3. В `ReplicatedStorage` создай ModuleScript `GameConfig` и вставь код из `src/ReplicatedStorage/GameConfig.lua`.
4. В `ServerScriptService` создай Script `PetServer` и вставь код из `src/ServerScriptService/PetServer.lua`.
5. В `StarterGui` создай Script `ClientUI` и вставь код из `src/StarterGui/ClientUI.lua`.
6. Запусти игру. Используй UI или подойди к нужной локации и нажми `E`.

Игрок получает 1000 стартовых монет. Атрибуты `CurrentPet`, `PetCollection` и `PetsCollected` сохраняют результат.

## Донат

В `GameConfig.lua` замени `ProductId = 0` на ID своих developer products Roblox. Пока ID не указаны, донат-шоп покажет предупреждение. Платежи обрабатывает Roblox.
