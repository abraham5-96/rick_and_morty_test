# Rick and Morty Character Explorer

Тестовое приложение на Flutter для просмотра персонажей сериала «Рик и Морти», добавления их в избранное и оффлайн-доступа.

## Описание проекта

Приложение загружает список персонажей с [Rick and Morty API](https://rickandmortyapi.com/), позволяет:
- просматривать персонажей,
- искать по имени,
- фильтровать по статусу (живые, мёртвые, неизвестно),
- добавлять/удалять из избранного,
- смотреть детальную информацию о персонаже,
- работать в оффлайн-режиме (кэширование данных).

## Инструкция по запуску

**Клонируйте репозиторий в Visual Studio Code:**
   git clone https://github.com/abraham5-96/rick_and_morty_test.git
   cd rick_and_morty_test
   В терминале выполните следующие команды:
   1. flutter pub get
   2. flutter run(Убедитесь, что подключён эмулятор или реальное устройство)

Используемые технологии и архитектура
Технологии
    Flutter — UI framework.

    Provider — управление состоянием (ViewModel).

    Hive + shared_preferences — локальное кэширование и хранение избранного.

    http — запросы к REST API.

    cached_network_image — кэширование изображений.

    flutter_launcher_icons — иконка приложения.

Архитектура
Проект построен по принципу MVVM с репозиторием:

    models — модели данных (Character).

    repositories — слой доступа к данным (API + Hive кэш + SharedPreferences).

    viewmodels — бизнес-логика (HomeViewModel, FavoritesViewModel), уведомляют UI через ChangeNotifier.

    screens — UI-страницы (Home, Favorites, Detail).

    widgets — переиспользуемые компоненты (CharacterCard).

Кэширование:

    При успешном запросе страница персонажей сохраняется в Hive (characters_cache).

    Избранные персонажи хранятся как отдельные записи в favorites_cache + список ID в SharedPreferences.

    При отсутствии сети данные подгружаются из кэша.