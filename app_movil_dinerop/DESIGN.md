# DESIGN.md: bienvenida de DINEROP

Este documento describe el sistema visual del splash y de la bienvenida. Está construido en `lib/features/welcome/presentation/widgets/welcome_kit.dart`.

## Principios

- Jerarquía de color:
  - primario: blanco (el fondo)
  - secundario: el azul DINEROP del logo
  - terciario: el verde de la flecha del logo, solo en detalles como checks, barras de progreso, la señal que viaja y los destellos
- Dolarito es el protagonista: aparece arriba en cada pantalla y habla en primera persona desde un globo de diálogo.
- La seguridad se comunica con hechos concretos (SEPS, Superintendencia de Bancos, protección de datos), no con decoración.

Historial de direcciones descartadas por el propietario:
- "Papel de seguridad" sobre fondo verde.
- La misma dirección sobre fondo azul marino.
- El dorado como acento: se cambió por verde.

## Color (`BrandInk`)

| Token | Hex | Uso |
|---|---|---|
| white | `#FFFFFF` | Fondo de todas las pantallas y del splash nativo |
| navy | `#0F3A7D` | Marca, botón principal, progreso, íconos y texto del globo |
| navyDeep | `#0A2540` | Titulares |
| sky | `#EBF2FC` | Círculo de Dolarito, globo de diálogo, fondos de íconos y chip "Conexión segura" |
| skyLine | `#D5E3F7` | Aro de fondo y línea de la línea de tiempo |
| green | `#0D8A56` | Barras de progreso, arco de carga, paso 3, checks, señal que viaja y destellos |
| greenBright | `#22C07E` | Halo de Dolarito cuando pasa la señal |
| greenSoft | `#E8F8F1` | Franja "Plataforma legalmente constituida" |
| ink | `#0F172A` | Texto principal en tarjetas |
| slate | `#475569` | Texto secundario |
| line | `#E2E8F0` | Bordes y pista del progreso |

## Tipografía

La fuente es Archivo (variable, OFL, en `assets/fonts/`) y se aplica con `brandText()`.

| Elemento | Tamaño | Peso |
|---|---|---|
| Titulares | 29 (25 en pantallas bajas) | 800 |
| Títulos de tarjeta | 15 | 700 |
| Cuerpo | 13–15 | 400 |

## Componentes

- **BrandLockup:** el ícono de la app junto al nombre DINEROP en azul.
- **DolaritoStage:** un círculo azul suave con un aro fino y un anillo punteado interior, ambos quietos.
  - Solo en el splash un arco verde gira, como indicador de carga. En la bienvenida no hay arco: un arco quieto parecía una barra de progreso que no avanzaba.
- **SecureBadge:** pastilla verde clara con candado y "Segura", junto al logo en el encabezado de la bienvenida.
- **Pantalla 2, "Tus datos, protegidos":** Dolarito de seguridad (`dolarito_security.png`, con escudo y capa) y tres tarjetas blancas que se verifican una a una.
  - Tarjetas: "Conexión cifrada", "Datos cifrados y protegidos" y "Respaldo legal" (constituida en Ecuador, bajo la SEPS y la Superintendencia de Bancos).
  - Cada tarjeta, 1,5 s: un contorno verde con degradado recorre el filo, con una chispa en la punta; al cerrarse, una onda verde suave cruza la tarjeta desde el ícono, el ícono pasa a verde relleno y aparece un check verde.
  - El fondo de las tarjetas siempre es blanco: el verde solo está en el contorno, el ícono y el check.
  - Al terminar las tres aparece "Entorno seguro verificado" con un candado verde. La pantalla dura 9 s para que la secuencia termine.
  - La secuencia empieza cada vez que la pantalla se vuelve visible. Con movimiento reducido todo aparece ya verificado.
  - En el splash el arco gira como indicador de carga.
  - En la bienvenida el arco queda fijo, con un punto verde.
  - Al cambiar de pose, la imagen entra con un fundido y un leve escalado.
- **CooperativeNetwork** (pantalla 3 de la bienvenida y pestaña Cooperativas de la app, con colores para tema claro y oscuro):
  - Disposición: "Tú" abajo, Dolarito al centro con aro azul y el sello DINEROP, y las cooperativas arriba, solo con su logo y un check verde. Detrás lleva un halo azul suave con anillos punteados.
  - Armado (unos 2,6 s): aparecen Dolarito y "Tú", se traza la línea punteada entre ambos, luego entra cada cooperativa con su línea curva y al final su check verde.
  - Ciclo (2,8 s, se repite): una señal verde con estela sube de "Tú" a Dolarito, que se ilumina; después se reparte a las tres cooperativas a la vez y cada una responde con un destello verde.
  - Solo se anima mientras la pantalla está visible y se vuelve a armar al regresar a ella. Con movimiento reducido se muestra completa y quieta.
  - En esta pantalla se recoge el Dolarito de arriba, porque aquí él es el centro de la red.
- **BrandButton:** azul, radio 16, 58 de alto, con la flecha blanca dentro de un círculo claro.
- **Tarjetas:** blancas, radio 20, borde `line` y sombra azul muy suave.
- **Progreso tipo historias:** barras redondeadas de 5 px; el relleno es verde y la pista es gris claro.

## Movimiento

- Con `disableAnimations` el arco no gira y los cambios de pose son inmediatos.
- El contenido de cada pantalla entra escalonado (`AppFadeSlideIn`).
