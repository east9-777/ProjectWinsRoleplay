/*---------------------------------------------------------------------------------------------
 *  File: Player/Fly.pwn
 *  Created at: 03/06/2025 13:07
 *
 *  Code Copyright © Maicol Castro <maicolcastro.abc@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

static enum {
    kMoveDirection_None,
    kMoveDirection_Left,
    kMoveDirection_Right,
    kMoveDirection_Back,
    kMoveDirection_Forward,
    kMoveDirection_BackLeft,
    kMoveDirection_ForwardLeft,
    kMoveDirection_BackRight,
    kMoveDirection_ForwardRight,
}

static bool:gPIsFlying[MAX_PLAYERS];
static gPLastMove[MAX_PLAYERS];
static gPCamera[MAX_PLAYERS];
static gPMoveDirection[MAX_PLAYERS];
static Float:gPSpeed[MAX_PLAYERS];

stock Player_IsFlying(playerid) {
    return gPIsFlying[playerid];
}

Player_ToggleFly(playerid, bool:toggle) {
    if (gPIsFlying[playerid] == toggle)
        return;

    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);

    if (toggle) {
        gPCamera[playerid] = CreatePlayerObject(playerid, 19300, x, y, z, 0.0, 0.0, 0.0);

        TogglePlayerSpectating(playerid, true);
        AttachCameraToPlayerObject(playerid, gPCamera[playerid]);

        gPMoveDirection[playerid] = kMoveDirection_None;
        gPSpeed[playerid] = 50.0;

        Notification_Show(playerid, eNotificationKind_Info, "PRESSIONE C PARA ALTERAR A VELOCIDADE");
    }
    else {
        new Float:angle;
        GetPlayerFacingAngle(playerid, angle);

        SetSpawnInfo(
            playerid,
            NO_TEAM,
            GetPlayerSkin(playerid),
            x, y, z,
            angle
        );

        TogglePlayerSpectating(playerid, false);
        DestroyPlayerObject(playerid, gPCamera[playerid]);
    }

    gPIsFlying[playerid] = toggle;
}

hook OnPlayerConnect(playerid) {
    gPIsFlying[playerid] = false;

    return 1;
}

hook OnPlayerCharUnloaded(playerid) {
    gPIsFlying[playerid] = false;

    return 1;
}

DIALOG:PlayerFly_ChangeSpeed(playerid, response, listitem, inputtext[]) {
    if (!response)
        return 1;

    new Float:speed;

    if (sscanf(inputtext, "f", speed) || speed < 1.0)
        return Notification_Show(playerid, eNotificationKind_Error, "VALOR INVALIDO");

    gPSpeed[playerid] = speed;

    return Notification_Show(playerid, eNotificationKind_Success, "VELOCIDADE ATUALIZADA");
}

hook OnPlayerKeyStateChange(playerid, newkeys, oldkeys) {
    if (!gPIsFlying[playerid])
        return 1;

    if (PRESSED(KEY_CROUCH)) {
        format(gHugeBuffer, kHugeBufferLength, "Velocidade atual: %.2f\nDigite o novo valor de velocidade abaixo:", gPSpeed[playerid]);
        DialogShow(playerid, PlayerFly_ChangeSpeed, DIALOG_STYLE_INPUT, 0, COLOUR_WINS_CODE "WINS Roleplay {FFFFFF}- Fly Speed", gHugeBuffer, "Confirmar", "Cancelar");
    }

    return 1;
}

hook OnPlayerUpdate(playerid) {
    if (!gPIsFlying[playerid])
        return 1;

    if (GetTickCount() - gPLastMove[playerid] < 100)
        return 1;

    new keys, upDown, leftRight;
    GetPlayerKeys(playerid, keys, upDown, leftRight);

    if (upDown != 0 || leftRight != 0) {
        gPMoveDirection[playerid] = GetMoveDirectionFromKeys(upDown, leftRight);
        MoveCamera(playerid, (keys & KEY_SPRINT) != 0);
    }
    else {
        if (IsPlayerObjectMoving(playerid, gPCamera[playerid]))
            StopPlayerObject(playerid, gPCamera[playerid]);
    }

    return 1;
}

static MoveCamera(playerid, bool:boost) {
    new Float:camPosX, Float:camPosY, Float:camPosZ;
    new Float:frontVecX, Float:frontVecY, Float:frontVecZ;

    GetPlayerCameraPos(playerid, camPosX, camPosY, camPosZ);
    GetPlayerCameraFrontVector(playerid, frontVecX, frontVecY, frontVecZ);

    new Float:newCamPosX, Float:newCamPosY, Float:newCamPosZ;

    GetNextCameraPosition(
        gPMoveDirection[playerid],
        camPosX, camPosY, camPosZ,
        frontVecX, frontVecY, frontVecZ,
        newCamPosX, newCamPosY, newCamPosZ
    );

    MovePlayerObject(
        playerid,
        gPCamera[playerid],
        newCamPosX, newCamPosY, newCamPosZ,
        boost ? gPSpeed[playerid] * 1.5 : gPSpeed[playerid]
    );

    gPLastMove[playerid] = GetTickCount();

    return 1;
}

static GetNextCameraPosition(
    moveDirection,
    Float:camPosX, Float:camPosY, Float:camPosZ,
    Float:frontVecX, Float:frontVecY, Float:frontVecZ,
    &Float:newCamPosX, &Float:newCamPosY, &Float:newCamPosZ
) {
    new const Float:kOffsetX = frontVecX * 6000.0;
    new const Float:kOffsetY = frontVecY * 6000.0;
    new const Float:kOffsetZ = frontVecZ * 6000.0;

    switch (moveDirection) {
        case kMoveDirection_Forward: {
            newCamPosX = camPosX + kOffsetX;
            newCamPosY = camPosY + kOffsetY;
            newCamPosZ = camPosZ + kOffsetZ;
        }

        case kMoveDirection_Back: {
            newCamPosX = camPosX - kOffsetX;
            newCamPosY = camPosY - kOffsetY;
            newCamPosZ = camPosZ - kOffsetZ;
        }

        case kMoveDirection_Left: {
            newCamPosX = camPosX - kOffsetY;
            newCamPosY = camPosY + kOffsetX;
            newCamPosZ = camPosZ;
        }

        case kMoveDirection_Right: {
            newCamPosX = camPosX + kOffsetY;
            newCamPosY = camPosY - kOffsetX;
            newCamPosZ = camPosZ;
        }

        case kMoveDirection_BackLeft: {
            newCamPosX = camPosX + (-kOffsetX - kOffsetY);
            newCamPosY = camPosY + (-kOffsetY + kOffsetX);
            newCamPosZ = camPosZ - kOffsetZ;
        }

        case kMoveDirection_BackRight: {
            newCamPosX = camPosX + (-kOffsetX + kOffsetY);
            newCamPosY = camPosY + (-kOffsetY - kOffsetX);
            newCamPosZ = camPosZ - kOffsetZ;
        }

        case kMoveDirection_ForwardLeft: {
            newCamPosX = camPosX + (kOffsetX - kOffsetY);
            newCamPosY = camPosY + (kOffsetY + kOffsetX);
            newCamPosZ = camPosZ + kOffsetZ;
        }

        case kMoveDirection_ForwardRight: {
            newCamPosX = camPosX + (kOffsetX + kOffsetY);
            newCamPosY = camPosY + (kOffsetY - kOffsetX);
            newCamPosZ = camPosZ + kOffsetZ;
        }
    }
}

static GetMoveDirectionFromKeys(upDown, leftRight) {
    if (leftRight < 0) {
        if (upDown < 0)
            return kMoveDirection_ForwardLeft;

        if (upDown > 0)
            return kMoveDirection_BackLeft;

        return kMoveDirection_Left;
    }

    if (leftRight > 0) {
        if (upDown < 0)
            return kMoveDirection_ForwardRight;

        if (upDown > 0)
            return kMoveDirection_BackRight;

        return kMoveDirection_Right;
    }

    if (upDown < 0)
        return kMoveDirection_Forward;

    if (upDown > 0)
        return kMoveDirection_Back;

    return kMoveDirection_None;
}
