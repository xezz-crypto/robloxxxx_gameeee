# robloxxxx_gameeee

Прототип Roblox-режима с питомцами. Игрок подходит к станции и нажимает E — питомец выдаётся сразу, без ожидания. Питомец следует за игроком, а атрибуты `CurrentPet`, `PetCollection` и `PetsCollected` сохраняют результат.

## Что внутри

- `src/ReplicatedStorage/Pets.lua` — каталог питомцев, редкости и веса выпадения.
- `src/ServerScriptService/PetServer.lua` — станция, выдача питомца и следование за игроком.

## Запуск в Roblox Studio

1. Создайте пустой проект Roblox.
2. В `ReplicatedStorage` создайте ModuleScript `Pets` и вставьте код из `src/ReplicatedStorage/Pets.lua`.
3. В `ServerScriptService` создайте Script `PetServer` и вставьте код из `src/ServerScriptService/PetServer.lua`.
4. Запустите игру. Подойдите к серой платформе `PetStation` и нажмите E.

Питомец появится сразу. Каждое нажатие меняет текущего питомца, добавляет его в `PetCollection` и увеличивает `PetsCollected`.
