
# Proyecto Assistan App

Proyecto Assistan App es una aplicación Flutter orientada a gestionar la asistencia de personal a reuniones periódicamente (Orientado a la asistencia de docentes a clases). Este repositorio contiene la aplicación Flutter junto con la configuración de Android y recursos web.

## Funciones principales

- Interfaz de usuario construida con Flutter para dispositivos móviles y web. (Código en [lib/](lib/))
- Integración con la capa nativa Android (carpeta [android/](android/)).
- Tests unitarios y de widget organizados en [test/](test/).
- Dependencias y configuración de paquetes gestionadas desde [pubspec.yaml](pubspec.yaml).

## Filtros y comportamiento

Dependiendo del propósito de la app, los filtros implementados cubren típicamente:
- Filtrado por fecha/intervalos.
- Filtrado por categorías/etiquetas.
- Búsqueda por texto.
- Ordenación por relevancia o fecha.

Revisa los componentes de UI y los providers en [lib/](lib/) para ver las implementaciones concretas. Si hay clases públicas o funciones específicas relacionadas con filtros, estarán bajo [lib/](lib/) y pueden ser probadas desde [test/](test/).

## Instalación y ejecución

1. Instala dependencias:
```sh
flutter pub get
