# Product

<!-- impeccable:product-schema 1 -->

## Platform

android

<!-- Inferido: app Flutter con Material 3 que se compila para Android e iOS sin adaptar el lenguaje visual por sistema. Android es el objetivo principal; iOS usa la misma interfaz. -->

## Users

Personas en Ecuador que buscan un crédito (consumo o microcrédito) o una inversión en cooperativas de ahorro y crédito. Abren la app en su teléfono para comparar opciones, enviar una solicitud y seguir su estado. Durante el proceso entregan datos personales y financieros sensibles (identidad, ingresos, garantes), así que necesitan sentir desde el primer segundo que el lugar es serio y seguro.

## Product Purpose

DINEROP conecta a una persona con varias cooperativas de ahorro y crédito en una sola plataforma. La persona simula, completa su perfil una vez y envía su solicitud a las cooperativas participantes, que responden con ofertas. El éxito es que la persona confíe lo suficiente para completar su perfil y enviar la solicitud, y que entienda en todo momento en qué estado está.

## Positioning

Una sola solicitud llega a varias cooperativas reguladas a la vez, en lugar de ir cooperativa por cooperativa. DINEROP es el intermediario que ordena el proceso; las cooperativas son quienes otorgan el crédito.

## Operating Context

- Uso en teléfono, a menudo en momentos cortos y con conexión variable.
- La bienvenida se muestra en cada inicio de la app, incluso con sesión iniciada (decisión confirmada), con opción de saltarla. Tiene formato de "historias" que avanzan solas, se pausan al mantener presionado y se navegan tocando los bordes.
- Flujos posteriores: login/registro, onboarding de perfil, simuladores, solicitudes, cooperativas, perfil.

## Capabilities and Constraints

- Stack: Flutter, Riverpod, GoRouter, Material 3. Tema claro y oscuro.
- Las animaciones compartidas viven en `lib/core/motion/` y deben respetar "reducir movimiento".
- Idioma: español de Ecuador.

## Brand Commitments

- Nombre: DINEROP (en mayúsculas en la marca).
- Mascota: **Dolarito**, una moneda dorada con el signo $, gorra, guantes, piernas y zapatillas verdes. Es el guía protagonista de la bienvenida y habla en primera persona. Tiene 11 expresiones en `assets/images/dolarito/` (greeting, happy, excited, explaining, motivated, proud, thinking, waiting, nervous, worried, sad).
- Ícono de la app: escudo blanco con $ sobre azul, con una flecha verde ascendente (`assets/icon/app_icon.png`).
- Voz: cercana y clara, sin exageraciones; nunca promete aprobación de crédito.

## Evidence on Hand

- Afirmaciones regulatorias confirmadas como reales y verificables: DINEROP es una plataforma legalmente constituida en la República del Ecuador, y opera bajo el marco de la SEPS (Superintendencia de Economía Popular y Solidaria) y la Superintendencia de Bancos del Ecuador.
- Cooperativas aliadas con logo disponible: Alianza del Valle, Tulcán Ltda., Unión El Ejido (`assets/images/cooperatives/`).
- No existen testimonios, cifras de usuarios, montos desembolsados ni certificaciones adicionales: no inventarlos.

## Product Principles

1. La confianza se demuestra con hechos verificables, no con adjetivos.
2. Claridad antes que persuasión: la persona siempre sabe qué pasa con sus datos y su solicitud.
3. Dolarito acompaña y explica; nunca presiona ni promete resultados.
4. Las cooperativas otorgan el crédito; DINEROP no se presenta como banco.

## Accessibility & Inclusion

- Respetar "reducir movimiento" del sistema.
- Texto legible con tamaños de fuente del sistema aumentados; contraste suficiente en claro y oscuro.
