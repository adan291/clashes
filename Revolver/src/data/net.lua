-- Números de la red (Spec 011 R2). Valores por defecto de server.cfg y límites del protocolo.
-- server.cfg los cambia sin tocar código; el tamaño máximo del mensaje es del protocolo.
local M = {}

M.protocol_version = 1
M.max_message_bytes = 2048 -- tamaño máximo de un mensaje completo
M.max_string = 64          -- longitud máxima por defecto de un texto dentro de un mensaje
M.max_int = 2000000000     -- tope de los enteros del protocolo

-- Opciones de server.cfg: tipo, mínimo y máximo (o patrón), y valor por defecto.
M.config = {
    port = { type = "int", min = 0, max = 65535, default = 24680 },
    bind = { type = "str", pattern = "^[%w%.%*:]+$", max_len = 64, default = "127.0.0.1" },
    data_dir = { type = "str", pattern = "^[%w_%-]+$", max_len = 32, default = "server_data" },
    max_connections = { type = "int", min = 1, max = 64, default = 16 },
    max_msgs_per_sec = { type = "int", min = 1, max = 100, default = 10 },
    max_invalid = { type = "int", min = 1, max = 100, default = 5 },
    max_players = { type = "int", min = 1, max = 100000, default = 500 },
    queue_wait_secs = { type = "int", min = 1, max = 300, default = 20 }, -- R5.1: espera antes de ofrecer una foto
    live_build_secs = { type = "int", min = 3, max = 120, default = 15 }, -- R5.2: tiempo para enviar la construcción tras emparejar
    live_load_secs = { type = "int", min = 3, max = 300, default = 45 },  -- R5.3: carga simultánea
    live_turn_secs = { type = "int", min = 2, max = 120, default = 20 },  -- R5.3: reloj de cada turno
    live_reconnect_secs = { type = "int", min = 1, max = 300, default = 30 }, -- R5.5: plazo para volver tras una caída
}

-- Directo (R5.2 a R5.4). Un mensaje con eventos puede pasar de max_message_bytes (una ráfaga larga).
M.live_max_bytes = 16384
M.live_max_seq = 100000       -- tope del contador de actualizaciones de un duelo

-- Cola del directo (R5.1). Se empareja por mejor racha PvP del servidor: al entrar vale una
-- diferencia de `queue_range` rachas y cada `queue_range_step_secs` de espera se suma una más.
M.queue_range = 2
M.queue_range_step_secs = 5

-- Identidad (R3). El token son 16 bytes aleatorios en hexadecimal (32 caracteres).
M.token_bytes = 16
M.token_len = M.token_bytes * 2
M.max_register_per_connection = 3 -- registros por conexión: frena el relleno de la tabla de jugadores
M.players_file = "players.txt"

-- Fotos y resultados (R4). Un mensaje con foto y registro o con la lista de fotos puede pasar de
-- max_message_bytes: cada tipo declara su tope, y max_upload_bytes es el techo de todos.
M.max_upload_bytes = 65536
M.max_actions = 4000          -- acciones de un registro que el servidor acepta repetir
M.max_log_depth = 8           -- profundidad de tablas al leer un registro
M.max_log_nodes = 40000       -- valores al leer un registro
M.photos_file = "photos.txt"  -- fotos del servidor (una línea por foto, con su dueño)
M.pvp_file = "pvp.txt"        -- victorias, derrotas y mejor racha PvP por jugador
M.max_photos = 2000           -- fotos guardadas en total
M.photos_per_player = 20      -- las más antiguas de cada jugador se descartan
M.photo_list_max = 60         -- fotos que el servidor envía a La Horca (las de más racha de la semana)
M.photo_refresh_secs = 30     -- el cliente vuelve a pedir la lista pasado este tiempo

-- Tabla semanal y desafío del día (R4.4, R4.5). board.txt guarda la semana en curso y los
-- resultados del desafío de los últimos días.
M.board_file = "board.txt"
M.board_size = 10             -- puestos que se enseñan (tu puesto va aparte si estás fuera)
M.daily_keep_days = 3         -- fechas del desafío que el servidor recuerda
M.board_refresh_secs = 15     -- la pantalla de la tabla vuelve a pedirla pasado este tiempo

-- Cliente: dirección del servidor (R6.4, por defecto ninguna) y reintentos.
M.address_max_len = 64
M.connect_timeout_secs = 5   -- sin respuesta en este tiempo, se da por caída la conexión
M.reconnect_secs = 10        -- espera entre reintentos tras una caída

-- Filtro básico de palabras del nombre (R3.2). Se aplica al nombre en minúsculas, sin tilde, con
-- cifras por letras (0=o, 1=i, 3=e, 4=a, 5=s, 7=t) y letras repetidas reducidas a una.
-- `any`: palabras largas que no pueden aparecer en ningún sitio del nombre (sin espacios).
-- `word`: palabras cortas que solo cuentan si son una palabra entera del nombre (para no vetar
-- "Disputa" por "puta"). Lista provisional y corta; el usuario la ajusta (D-114).
M.name_filter = {
    any = { "mierda", "cabron", "gilipollas", "pendejo", "maricon", "hijoputa", "violador", "negrata",
        "sudaca", "follar", "chingar", "culero", "hitler", "retrasado", "subnormal" },
    word = { "puta", "puto", "putas", "putos", "nazi", "verga", "polla", "pollas", "zorra", "marica",
        "joder", "jodete", "idiota", "imbecil", "cabrona", "gilipolla" },
}

-- Pasado este múltiplo del límite de mensajes por segundo, se corta la conexión.
M.flood_factor = 3

return M
