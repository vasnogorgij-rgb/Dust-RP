#include <a_samp>

#define DIALOG_REGISTER 1000
#define DIALOG_LOGIN 1001
#define DIALOG_JOBS 1002

#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x33CC66FF
#define COLOR_RED 0xFF4444FF
#define COLOR_BLUE 0x3399FFFF

enum E_PLAYER
{
    bool:Logged,
    Money,
    Level,
    Job
};

new PlayerInfo[MAX_PLAYERS][E_PLAYER];
new AccountHash[MAX_PLAYERS][65];

new DB:gDatabase;

new const JobNames[][] =
{
    "Безработный",
    "Таксист",
    "Механик",
    "Дальнобойщик"
};

main()
{
    print("DUST RP | Modern RolePlay");
}

public OnGameModeInit()
{
    SetGameModeText("Dust RP | Modern");
    AddPlayerClass(0, 1481.0, -1771.0, 18.8,
        90.0, 0, 0, 0, 0, 0, 0);

    gDatabase = db_open("dust.db");

    new query[512];

    format(query, sizeof(query),
        "CREATE TABLE IF NOT EXISTS accounts (name TEXT PRIMARY KEY, password TEXT NOT NULL, money INTEGER DEFAULT 5000, level INTEGER DEFAULT 1, job INTEGER DEFAULT 0)");

    db_query(gDatabase, query);

    print("[DUST RP] SQLite database loaded.");
    return 1;
}

public OnGameModeExit()
{
    db_close(gDatabase);
    return 1;
}

public OnPlayerConnect(playerid)
{
    new name[MAX_PLAYER_NAME];
    new escapedName[MAX_PLAYER_NAME * 2];
    new query[256];

    GetPlayerName(playerid, name, sizeof(name));
    SQL_Escape(name, escapedName, sizeof(escapedName));

    PlayerInfo[playerid][Logged] = false;

    format(query, sizeof(query),
        "SELECT * FROM accounts WHERE name='%s'",
        escapedName);

    new DBResult:result = db_query(gDatabase, query);

    if (db_num_rows(result) > 0)
    {
        db_get_field_assoc(result, "password",
            AccountHash[playerid], 65);

        PlayerInfo[playerid][Money] =
            db_get_field_assoc_int(result, "money");

        PlayerInfo[playerid][Level] =
            db_get_field_assoc_int(result, "level");

        PlayerInfo[playerid][Job] =
            db_get_field_assoc_int(result, "job");

        db_free_result(result);

        ShowPlayerDialog(playerid, DIALOG_LOGIN,
            DIALOG_STYLE_PASSWORD,
            "DUST RP | Авторизация",
            "Аккаунт найден!\nВведи свой пароль:",
            "Войти", "Выход");
    }
    else
    {
        db_free_result(result);

        ShowPlayerDialog(playerid, DIALOG_REGISTER,
            DIALOG_STYLE_PASSWORD,
            "DUST RP | Регистрация",
            "Добро пожаловать!\nПридумай пароль (4-31 символ):",
            "Создать", "Выход");
    }

    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    SaveAccount(playerid);
    PlayerInfo[playerid][Logged] = false;
    return 1;
}

stock SaveAccount(playerid)
{
    if (!PlayerInfo[playerid][Logged]) return 1;

    new name[MAX_PLAYER_NAME];
    new escapedName[MAX_PLAYER_NAME * 2];
    new query[512];

    GetPlayerName(playerid, name, sizeof(name));
    SQL_Escape(name, escapedName, sizeof(escapedName));

    format(query, sizeof(query),
        "UPDATE accounts SET money=%d, level=%d, job=%d WHERE name='%s'",
        PlayerInfo[playerid][Money],
        PlayerInfo[playerid][Level],
        PlayerInfo[playerid][Job],
        escapedName);

    db_query(gDatabase, query);
    return 1;
}

public OnDialogResponse(playerid, dialogid, response,
    listitem, inputtext[])
{
    if (!response)
    {
        Kick(playerid);
        return 1;
    }

    if (dialogid == DIALOG_REGISTER)
    {
        if (strlen(inputtext) < 4 || strlen(inputtext) > 31)
        {
            ShowPlayerDialog(playerid, DIALOG_REGISTER,
                DIALOG_STYLE_PASSWORD,
                "DUST RP | Регистрация",
                "Пароль должен содержать 4-31 символ.",
                "Повторить", "Выход");
            return 1;
        }

        new name[MAX_PLAYER_NAME];
        new escapedName[MAX_PLAYER_NAME * 2];
        new hash[65];
        new query[512];

        GetPlayerName(playerid, name, sizeof(name));

        SHA256_PassHash(inputtext, name, hash, sizeof(hash));

        SQL_Escape(name, escapedName, sizeof(escapedName));

        format(query, sizeof(query),
            "INSERT INTO accounts (name,password,money,level,job) VALUES ('%s','%s',5000,1,0)",
            escapedName, hash);

        db_query(gDatabase, query);

        PlayerInfo[playerid][Money] = 5000;
        PlayerInfo[playerid][Level] = 1;
        PlayerInfo[playerid][Job] = 0;
        PlayerInfo[playerid][Logged] = true;

        SendClientMessage(playerid, COLOR_GREEN,
            !"Добро пожаловать в DUST RP!");

        SpawnPlayer(playerid);
        return 1;
    }

    if (dialogid == DIALOG_LOGIN)
    {
        new name[MAX_PLAYER_NAME];
        new hash[65];

        GetPlayerName(playerid, name, sizeof(name));

        SHA256_PassHash(inputtext, name, hash, sizeof(hash));

        if (strcmp(hash, AccountHash[playerid], false) != 0)
        {
            ShowPlayerDialog(playerid, DIALOG_LOGIN,
                DIALOG_STYLE_PASSWORD,
                "DUST RP | Ошибка",
                "Неверный пароль! Попробуй ещё раз:",
                "Войти", "Выход");
            return 1;
        }

        PlayerInfo[playerid][Logged] = true;

        SendClientMessage(playerid, COLOR_GREEN,
            "Авторизация успешна!");

        SpawnPlayer(playerid);
        return 1;
    }

    if (dialogid == DIALOG_JOBS)
    {
        PlayerInfo[playerid][Job] = listitem + 1;

        new msg[128];

        format(msg, sizeof(msg),
            "Ты устроился: %s",
            JobNames[PlayerInfo[playerid][Job]]);

        SendClientMessage(playerid, COLOR_GREEN, msg);

        SaveAccount(playerid);
        return 1;
    }

    return 1;
}

public OnPlayerSpawn(playerid)
{
    if (!PlayerInfo[playerid][Logged]) return 1;

    SetPlayerPos(playerid, 1481.0, -1771.0, 18.8);
    SetPlayerFacingAngle(playerid, 90.0);
    SetCameraBehindPlayer(playerid);

    ResetPlayerMoney(playerid);
    GivePlayerMoney(playerid, PlayerInfo[playerid][Money]);

    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!PlayerInfo[playerid][Logged]) return 1;

    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, COLOR_BLUE,
            "DUST RP: /stats /job /payday /help");
        return 1;
    }

    if (!strcmp(cmdtext, "/stats", true))
    {
        new msg[160];

        format(msg, sizeof(msg),
            "Уровень: %d | Деньги: $%d | Работа: %s",
            PlayerInfo[playerid][Level],
            PlayerInfo[playerid][Money],
            JobNames[PlayerInfo[playerid][Job]]);

        SendClientMessage(playerid, COLOR_WHITE, msg);
        return 1;
    }

    if (!strcmp(cmdtext, "/job", true))
    {
        ShowPlayerDialog(playerid, DIALOG_JOBS,
            DIALOG_STYLE_LIST,
            "DUST RP | Работы",
            "Таксист\nМеханик\nДальнобойщик",
            "Выбрать", "Закрыть");
        return 1;
    }

    if (!strcmp(cmdtext, "/payday", true))
    {
        if (PlayerInfo[playerid][Job] == 0)
        {
            SendClientMessage(playerid, COLOR_RED,
                "Сначала устройся на работу: /job");
            return 1;
        }

        PlayerInfo[playerid][Money] += 500;

        GivePlayerMoney(playerid, 500);

        SendClientMessage(playerid, COLOR_GREEN,
            "Зарплата получена: $500");

        SaveAccount(playerid);
        return 1;
    }

    return 0;
}

// Safe SQLite string escaping
stock SQL_Escape(const source[], dest[], dest_size)
{
    new i, j;

    while (source[i] != '\0' && j < dest_size - 1)
    {
        if (source[i] == 39)
        {
            if (j + 2 >= dest_size) break;
            dest[j++] = 39;
            dest[j++] = 39;
        }
        else
        {
            dest[j++] = source[i];
        }
        i++;
    }

    dest[j] = '\0';
    return 1;
}
