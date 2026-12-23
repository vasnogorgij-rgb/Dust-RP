#include <a_samp>

#define DIALOG_REGISTER 1000
#define DIALOG_LOGIN 1001
#define DIALOG_JOBS 1002
#define DIALOG_GENDER 1003
#define DIALOG_SKIN 1004
#define DIALOG_PREVIEW 1005

#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x33CC66FF
#define COLOR_RED 0xFF4444FF
#define COLOR_BLUE 0x3399FFFF

enum E_PLAYER
{
    bool:Logged,
    Money,
    Level,
    Job,
    Gender,
    Skin
};

new PlayerInfo[MAX_PLAYERS][E_PLAYER];
new PreviewIndex[MAX_PLAYERS];
new AccountHash[MAX_PLAYERS][65];

new DB:gDatabase;

new const JobNames[][] =
{
    "\xC1;\xE5;\xE7;\xF0;\xE0;\xE1;\xEE;\xF2;\xED;\xFB;\xE9;",
    "\xD2;\xE0;\xEA;\xF1;\xE8;\xF1;\xF2;",
    "\xCC;\xE5;\xF5;\xE0;\xED;\xE8;\xEA;",
    "\xC4;\xE0;\xEB;\xFC;\xED;\xEE;\xE1;\xEE;\xE9;\xF9;\xE8;\xEA;"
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
        "CREATE TABLE IF NOT EXISTS accounts (name TEXT PRIMARY KEY, password TEXT NOT NULL, money INTEGER DEFAULT 5000, level INTEGER DEFAULT 1, job INTEGER DEFAULT 0, gender INTEGER DEFAULT 0, skin INTEGER DEFAULT 0)");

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

        PlayerInfo[playerid][Gender] =
            db_get_field_assoc_int(result, "gender");

        PlayerInfo[playerid][Skin] =
            db_get_field_assoc_int(result, "skin");

        db_free_result(result);

        ShowPlayerDialog(playerid, DIALOG_LOGIN,
            DIALOG_STYLE_PASSWORD,
            "DUST RP | \xC0;\xE2;\xF2;\xEE;\xF0;\xE8;\xE7;\xE0;\xF6;\xE8;\xFF;",
            "\xC0;\xEA;\xEA;\xE0;\xF3;\xED;\xF2; \xED;\xE0;\xE9;\xE4;\xE5;\xED;!\n\xC2;\xE2;\xE5;\xE4;\xE8; \xF1;\xE2;\xEE;\xE9; \xEF;\xE0;\xF0;\xEE;\xEB;\xFC;:",
            "\xC2;\xEE;\xE9;\xF2;\xE8;", "\xC2;\xFB;\xF5;\xEE;\xE4;");
    }
    else
    {
        db_free_result(result);

        ShowPlayerDialog(playerid, DIALOG_REGISTER,
            DIALOG_STYLE_PASSWORD,
            "DUST RP | \xD0;\xE5;\xE3;\xE8;\xF1;\xF2;\xF0;\xE0;\xF6;\xE8;\xFF;",
            "\xC4;\xEE;\xE1;\xF0;\xEE; \xEF;\xEE;\xE6;\xE0;\xEB;\xEE;\xE2;\xE0;\xF2;\xFC;!\n\xCF;\xF0;\xE8;\xE4;\xF3;\xEC;\xE0;\xE9; \xEF;\xE0;\xF0;\xEE;\xEB;\xFC; (4-31 \xF1;\xE8;\xEC;\xE2;\xEE;\xEB;):",
            "\xD1;\xEE;\xE7;\xE4;\xE0;\xF2;\xFC;", "\xC2;\xFB;\xF5;\xEE;\xE4;");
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
        "UPDATE accounts SET money=%d, level=%d, job=%d, gender=%d, skin=%d WHERE name='%s'",
        PlayerInfo[playerid][Money],
        PlayerInfo[playerid][Level],
        PlayerInfo[playerid][Job],
        PlayerInfo[playerid][Gender],
        PlayerInfo[playerid][Skin],
        escapedName);

    db_query(gDatabase, query);
    return 1;
}

stock GetPreviewSkin(playerid)
{
    if (PlayerInfo[playerid][Gender] == 1)
    {
        switch (PreviewIndex[playerid])
        {
            case 0: return 7;
            case 1: return 23;
            case 2: return 29;
            case 3: return 60;
        }
    }
    else
    {
        switch (PreviewIndex[playerid])
        {
            case 0: return 12;
            case 1: return 31;
            case 2: return 40;
            case 3: return 55;
        }
    }
    return 7;
}
public OnDialogResponse(playerid, dialogid, response,
    listitem, inputtext[])
{
    if (!response)
    {
        if (dialogid == DIALOG_PREVIEW)
        {
            PreviewIndex[playerid] = 0;
            SetPlayerSkin(playerid, GetPreviewSkin(playerid));
            ShowPlayerDialog(playerid, DIALOG_PREVIEW,
                DIALOG_STYLE_LIST,
                "DUST RP | \xCF;\xF0;\xE8;\xEC;\xE5;\xF0;\xEE;\xF7;\xED;\xE0;\xFF;",
                "\xCF;\xF0;\xE5;\xE4;\xFB;\xE4;\xF3;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xD1;\xEB;\xE5;\xE4;\xF3;\xFE;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC; \xEF;\xE5;\xF0;\xF1;\xEE;\xED;\xE0;\xE6;",
                "\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC;", "\xCE;\xF2;\xEC;\xE5;\xED;\xE0;");
            return 1;
        }
        Kick(playerid);
        return 1;
    }

    if (dialogid == DIALOG_REGISTER)
    {
        if (strlen(inputtext) < 4 || strlen(inputtext) > 31)
        {
            ShowPlayerDialog(playerid, DIALOG_REGISTER,
                DIALOG_STYLE_PASSWORD,
                "DUST RP | \xD0;\xE5;\xE3;\xE8;\xF1;\xF2;\xF0;\xE0;\xF6;\xE8;\xFF;",
                "\xCF;\xE0;\xF0;\xEE;\xEB;\xFC; \xE4;\xEE;\xEB;\xE6;\xE5;\xED; \xF1;\xEE;\xE4;\xE5;\xF0;\xE6;\xE0;\xF2;\xFC; 4-31 \xF1;\xE8;\xEC;\xE2;\xEE;\xEB;.",
                "\xCF;\xEE;\xE2;\xF2;\xEE;\xF0;\xE8;\xF2;\xFC;", "\xC2;\xFB;\xF5;\xEE;\xE4;");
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
            "\xC4;\xEE;\xE1;\xF0;\xEE; \xEF;\xEE;\xE6;\xE0;\xEB;\xEE;\xE2;\xE0;\xF2;\xFC; \xE2; DUST RP!");

        ShowPlayerDialog(playerid, DIALOG_GENDER,
            DIALOG_STYLE_LIST,
            "DUST RP | \xC2;\xFB;\xE1;\xEE;\xF0; \xEF;\xE5;\xF0;\xF1;\xEE;\xED;\xE0;",
            "\xCC;\xF3;\xE6;\xF1;\xEA;\xEE;\xE9;\n\xC6;\xE5;\xED;\xF1;\xEA;\xE8;\xE9;",
            "\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC;", "\xC2;\xFB;\xF5;\xEE;\xE4;");
        return 1;
    }

    if (dialogid == DIALOG_GENDER)
    {
        PlayerInfo[playerid][Gender] = listitem + 1;
        PreviewIndex[playerid] = 0;

        SetSpawnInfo(playerid, 0, GetPreviewSkin(playerid),
            1481.0, -1771.0, 18.8, 90.0,
            0, 0, 0, 0, 0, 0);
        SpawnPlayer(playerid);
        SetPlayerSkin(playerid, GetPreviewSkin(playerid));
        SetPlayerPos(playerid, 1481.0, -1771.0, 18.8);
        SetPlayerFacingAngle(playerid, 90.0);
        SetCameraBehindPlayer(playerid);

        ShowPlayerDialog(playerid, DIALOG_PREVIEW,
            DIALOG_STYLE_LIST,
            "DUST RP | \xCF;\xF0;\xE8;\xEC;\xE5;\xF0;\xEE;\xF7;\xED;\xE0;\xFF;",
            "\xCF;\xF0;\xE5;\xE4;\xFB;\xE4;\xF3;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xD1;\xEB;\xE5;\xE4;\xF3;\xFE;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC; \xEF;\xE5;\xF0;\xF1;\xEE;\xED;\xE0;\xE6;",
            "\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC;", "\xCE;\xF2;\xEC;\xE5;\xED;\xE0;");
        return 1;
    }

    if (dialogid == DIALOG_PREVIEW)
    {
        if (listitem == 0)
            PreviewIndex[playerid] = (PreviewIndex[playerid] + 3) % 4;
        else if (listitem == 1)
            PreviewIndex[playerid] = (PreviewIndex[playerid] + 1) % 4;
        else if (listitem == 2)
        {
            PlayerInfo[playerid][Skin] = GetPreviewSkin(playerid);
            SaveAccount(playerid);
            SpawnPlayer(playerid);
            return 1;
        }

        SetPlayerSkin(playerid, GetPreviewSkin(playerid));
        ShowPlayerDialog(playerid, DIALOG_PREVIEW,
            DIALOG_STYLE_LIST,
            "DUST RP | \xCF;\xF0;\xE8;\xEC;\xE5;\xF0;\xEE;\xF7;\xED;\xE0;\xFF;",
            "\xCF;\xF0;\xE5;\xE4;\xFB;\xE4;\xF3;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xD1;\xEB;\xE5;\xE4;\xF3;\xFE;\xF9;\xE0;\xFF; \xEC;\xEE;\xE4;\xE5;\xEB;\xFC;\n\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC; \xEF;\xE5;\xF0;\xF1;\xEE;\xED;\xE0;\xE6;",
            "\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC;", "\xCE;\xF2;\xEC;\xE5;\xED;\xE0;");
        return 1;
    }

    if (dialogid == DIALOG_SKIN)
    {
        if (PlayerInfo[playerid][Gender] == 1)
        {
            switch (listitem)
            {
                case 0: PlayerInfo[playerid][Skin] = 7;
                case 1: PlayerInfo[playerid][Skin] = 23;
                case 2: PlayerInfo[playerid][Skin] = 29;
                case 3: PlayerInfo[playerid][Skin] = 60;
            }
        }
        else
        {
            switch (listitem)
            {
                case 0: PlayerInfo[playerid][Skin] = 12;
                case 1: PlayerInfo[playerid][Skin] = 31;
                case 2: PlayerInfo[playerid][Skin] = 40;
                case 3: PlayerInfo[playerid][Skin] = 55;
            }
        }

        SaveAccount(playerid);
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
                "DUST RP | \xCE;\xF8;\xE8;\xE1;\xEA;\xE0;",
                "\xCD;\xE5;\xE2;\xE5;\xF0;\xED;\xFB;\xE9; \xEF;\xE0;\xF0;\xEE;\xEB;\xFC;! \xCF;\xEE;\xEF;\xF0;\xEE;\xE1;\xF3;\xE9; \xE5;\xF9;\xB8; \xF0;\xE0;\xE7;:",
                "\xC2;\xEE;\xE9;\xF2;\xE8;", "\xC2;\xFB;\xF5;\xEE;\xE4;");
            return 1;
        }

        PlayerInfo[playerid][Logged] = true;

        SendClientMessage(playerid, COLOR_GREEN,
            "\xC0;\xE2;\xF2;\xEE;\xF0;\xE8;\xE7;\xE0;\xF6;\xE8;\xFF; \xF3;\xF1;\xEF;\xE5;\xF8;\xED;\xE0;!");

        SpawnPlayer(playerid);
        return 1;
    }

    if (dialogid == DIALOG_JOBS)
    {
        PlayerInfo[playerid][Job] = listitem + 1;

        new msg[128];

        format(msg, sizeof(msg),
            "\xD2;\xFB; \xF3;\xF1;\xF2;\xF0;\xEE;\xE8;\xEB;\xF1;\xFF;: %s",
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
    if (PlayerInfo[playerid][Skin] == 0)
    {
        PlayerInfo[playerid][Skin] = (PlayerInfo[playerid][Gender] == 2) ? 12 : 7;
        SaveAccount(playerid);
    }
    SetPlayerSkin(playerid, PlayerInfo[playerid][Skin]);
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
            "\xD3;\xF0;\xEE;\xE2;\xE5;\xED;\xFC;: %d | \xC4;\xE5;\xED;\xFC;\xE3;\xE8;: $%d | \xD0;\xE0;\xE1;\xEE;\xF2;\xE0;: %s",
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
            "DUST RP | \xD0;\xE0;\xE1;\xEE;\xF2;\xFB;",
            "\xD2;\xE0;\xEA;\xF1;\xE8;\xF1;\xF2;\n\xCC;\xE5;\xF5;\xE0;\xED;\xE8;\xEA;\n\xC4;\xE0;\xEB;\xFC;\xED;\xEE;\xE1;\xEE;\xE9;\xF9;\xE8;\xEA;",
            "\xC2;\xFB;\xE1;\xF0;\xE0;\xF2;\xFC;", "\xC7;\xE0;\xEA;\xF0;\xFB;\xF2;\xFC;");
        return 1;
    }

    if (!strcmp(cmdtext, "/payday", true))
    {
        if (PlayerInfo[playerid][Job] == 0)
        {
            SendClientMessage(playerid, COLOR_RED,
                "\xD1;\xED;\xE0;\xF7;\xE0;\xEB;\xE0; \xF3;\xF1;\xF2;\xF0;\xEE;\xE9;\xF1;\xFF; \xED;\xE0; \xF0;\xE0;\xE1;\xEE;\xF2;\xF3;: /job");
            return 1;
        }

        PlayerInfo[playerid][Money] += 500;

        GivePlayerMoney(playerid, 500);

        SendClientMessage(playerid, COLOR_GREEN,
            "\xC7;\xE0;\xF0;\xEF;\xEB;\xE0;\xF2;\xE0; \xEF;\xEE;\xEB;\xF3;\xF7;\xE5;\xED;\xE0;: $500");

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
