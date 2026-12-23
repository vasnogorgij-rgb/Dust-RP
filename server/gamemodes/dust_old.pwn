#include <a_samp>

#define DIALOG_REGISTER 1000
#define DIALOG_LOGIN 1001
#define DIALOG_MAIN 1002
#define DIALOG_JOBS 1003

#define COLOR_WHITE 0xFFFFFFFF
#define COLOR_GREEN 0x33CC66FF
#define COLOR_RED 0xFF4444FF
#define COLOR_BLUE 0x3399FFFF

enum PlayerData
{
    bool:Logged,
    Money,
    Level,
    Job
};

new PlayerInfo[MAX_PLAYERS][PlayerData];
new Password[MAX_PLAYERS][32];

new const JobNames[][] =
{
    "Безработный",
    "Таксист",
    "Механик",
    "Дальнобойщик"
};

main()
{
    print("================================");
    print("         DUST RP");
    print("      Modern RolePlay");
    print("================================");
}

public OnGameModeInit()
{
    SetGameModeText("Dust RP | Modern");
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_GLOBAL);
    ShowNameTags(1);
    SetWorldTime(12);
    SetWeather(10);
    UsePlayerPedAnims();
    AddPlayerClass(0, 1481.0, -1771.0, 18.8, 90.0, 0, 0, 0, 0, 0, 0);

    print("[DUST RP] GameMode started!");
    return 1;
}

public OnPlayerConnect(playerid)
{
    PlayerInfo[playerid][Logged] = false;
    PlayerInfo[playerid][Money] = 5000;
    PlayerInfo[playerid][Level] = 1;
    PlayerInfo[playerid][Job] = 0;

    SendClientMessage(playerid, COLOR_BLUE,
        "Добро пожаловать на Dust RP!");

    ShowPlayerDialog(playerid, DIALOG_REGISTER,
        DIALOG_STYLE_PASSWORD,
        "Dust RP | Регистрация",
        "Придумай пароль для тестового персонажа:",
        "Создать", "Выход");

    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    Password[playerid][0] = EOS;
    PlayerInfo[playerid][Logged] = false;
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
                "Регистрация",
                "Пароль должен содержать от 4 до 31 символа.",
                "Повторить", "Выход");
            return 1;
        }

        format(Password[playerid], 32, "%s", inputtext);
        PlayerInfo[playerid][Logged] = true;

        SendClientMessage(playerid, COLOR_GREEN,
            "Ты зарегистрирован! Добро пожаловать в Dust RP.");

        SpawnPlayer(playerid);
        return 1;
    }

    if (dialogid == DIALOG_JOBS)
    {
        PlayerInfo[playerid][Job] = listitem + 1;

        new msg[128];
        format(msg, sizeof(msg),
            "Ты устроился на работу: %s.",
            JobNames[PlayerInfo[playerid][Job]]);

        SendClientMessage(playerid, COLOR_GREEN, msg);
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

    SendClientMessage(playerid, COLOR_GREEN,
        "Ты находишься в городе Dust RP!");

    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!PlayerInfo[playerid][Logged]) return 1;

    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, COLOR_BLUE,
            "Команды: /stats /job /payday /help");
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
            "Dust RP | Центр занятости",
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
            "Ты получил зарплату: $500!");

        return 1;
    }

    return 0;
}
