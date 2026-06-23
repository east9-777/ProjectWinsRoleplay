/*---------------------------------------------------------------------------------------------
 *  Code Copyright © Jack Max <jackmaxsamp26@gmail.com>.
 *  All rights reserved.
 *
 *  Unauthorized copying of this file, via any medium, is strictly prohibited.
 *  Proprietary and confidential. Any use of this file requires permission from the authors.
 *--------------------------------------------------------------------------------------------*/

#include <YSI\YSI_Coding\y_hooks>

#define MAX_CHECKPOINTS_EVENTO 10
#define MAX_VAGAS_EVENTO    10
#define TEMPO_LIMITE_EV     600 // 10 minutos em segundos

enum {
	DIALOG_CRIAR_EVENTO,
	DIALOG_CONFIG_EVENTO
};

enum e_TIPOS_EVENTO {
    TIPO_EVENTO_PULA_PULA,
    TIPO_EVENTO_ROUBO_FORTE,//so exemplo msm
    TIPO_EVENTO_DERBY//so exemplo msm
}
new e_TIPOS_EVENTO:TipoEventoAtual;

new Float:CheckpointsEvento[MAX_CHECKPOINTS_EVENTO][3];
new QuantidadeCheckpoints = 0;
new CriandoCheckpointsID = -1;
new QuantidadeCheckpointsMarcados = 0;

new bool:EventoAtivo = false;
new bool:IniciandoEvento = false;

new Float:PremioEvento = 0.0;
new ModeloVeiculoEvento = 411; // Padrão Infernus, se o administrador não mudar
new ContadorVagas = 0;
new TempoEsperaContagem;
new TimerEsperaVisual;
new TempoDuracaoEvento;
new TimerEventoVisual; 

new bool:TestandoRota[MAX_PLAYERS];
new CheckpointAtual[MAX_PLAYERS];
new bool:ParticipandoEvento[MAX_PLAYERS];
new VeiculoDoPlayer[MAX_PLAYERS] = INVALID_VEHICLE_ID;
new TimerAbandono[MAX_PLAYERS];
new CheckpointEtapa[MAX_PLAYERS];
new Iterator:PlayersNoEvento<MAX_PLAYERS>;

//----------------------	COMANDOS 

CMD:criarevento(playerid, params[])
{
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;
	
	if(CriandoCheckpointsID != -1) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Já existe um administrador configurando um evento agora.");

    if(EventoAtivo || IniciandoEvento) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: ja existe um evento ativo.");

    ShowPlayerDialog(playerid, DIALOG_CRIAR_EVENTO, DIALOG_STYLE_LIST, "Criação de Evento", 
        "1. Evento Pula-Pula (Paraquedas)\n2. Roubo ao Carro-Forte\n3. Derby Móvel", "Selecionar", "Fechar");
    return 1;
}

CMD:iniciarevento(playerid, params[])
{
	if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    if(!IniciandoEvento) return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Nenhum evento aguardando inicio.");
    if(Iter_Count(PlayersNoEvento) < 1) return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Nao ha ninguém no evento.");
    
    KillTimer(TimerEsperaVisual);
    IniciarEventoLogica();
    SendClientMessageToAll(-1, "{00FF00}[EVENTO] {FFFFFF}:O administrador iniciou o evento antecipadamente!");
    return 1;
}

CMD:setarpoint(playerid, params[])
{
	if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    if(CriandoCheckpointsID != playerid) return 1;
	
	if(TipoEventoAtual != TIPO_EVENTO_PULA_PULA) {
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Este comando é exclusivo para o evento Pula-Pula.");
    }
    
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    
    if(QuantidadeCheckpointsMarcados > 0)
    {
        new Float:dist = GetDistanceBetweenPoints(x, y, z, 
            CheckpointsEvento[QuantidadeCheckpointsMarcados - 1][0], 
            CheckpointsEvento[QuantidadeCheckpointsMarcados - 1][1], 
            CheckpointsEvento[QuantidadeCheckpointsMarcados - 1][2]);

        if(dist < 5.0)
        {
            return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Você está muito próximo do checkpoint anterior! Vá para o próximo local.");
        }
    }
    
    CheckpointsEvento[QuantidadeCheckpointsMarcados][0] = x;
    CheckpointsEvento[QuantidadeCheckpointsMarcados][1] = y;
    CheckpointsEvento[QuantidadeCheckpointsMarcados][2] = z;

    QuantidadeCheckpointsMarcados++;

    new str[128];
    format(str, sizeof(str), "{00FF00}[CHECKPOINT] {FFFFFF}Ponto %d salvo em: %.2f, %.2f, %.2f", QuantidadeCheckpointsMarcados, x, y, z);
    SendClientMessage(playerid, -1, str);

    if(QuantidadeCheckpointsMarcados < QuantidadeCheckpoints)
    {
        format(str, sizeof(str), "{FFFF00}Vá para o ponto %d e use /setarpoint (Faltam %d)", QuantidadeCheckpointsMarcados + 1, QuantidadeCheckpoints - QuantidadeCheckpointsMarcados);
        SendClientMessage(playerid, -1, str);
    }
    else
    {
        SendClientMessage(playerid, -1, "{00FF00}Sucesso! Todos os pontos foram salvos. Iniciando convites...");
        CriandoCheckpointsID = -1;
        
        AbrirInscricoesEvento(); 
    }
    return 1;
}

CMD:cancelarcheckpoint(playerid, params[])
{
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    if(CriandoCheckpointsID == -1) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Ninguém está configurando um evento no momento.");

    if(CriandoCheckpointsID != playerid)
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Apenas quem iniciou a criação pode cancelar.");

    CriandoCheckpointsID = -1;
    QuantidadeCheckpointsMarcados = 0;
    IniciandoEvento = false;
    EventoAtivo = false;

    SendClientMessage(playerid, -1, "{FFFF00}[EVENTO] {FFFFFF}Você cancelou a criação dos checkpoints. O sistema foi resetado.");
    return 1;
}

CMD:testarota(playerid, params[])
{
	if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    if(CriandoCheckpointsID != -1) return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Aguarde terminar de setar os pontos.");
    if(QuantidadeCheckpointsMarcados == 0) return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Nenhum checkpoint setado.");

    TestandoRota[playerid] = true;
    ParticipandoEvento[playerid] = true; // Ativa a trava temporariamente para o teste
    CheckpointEtapa[playerid] = 1;
    CheckpointAtual[playerid] = 0;

    SendClientMessage(playerid, -1, "{FFFF00}[TESTE] {FFFFFF}Iniciando teste de rota. Vá até o primeiro ponto.");
    
    SetPlayerRaceCheckpoint(playerid, 0, 
        CheckpointsEvento[0][0], CheckpointsEvento[0][1], CheckpointsEvento[0][2], 
        CheckpointsEvento[1][0], CheckpointsEvento[1][1], CheckpointsEvento[1][2], 8.0);
    return 1;
}

CMD:abrirevento(playerid, params[])
{
    if (!Admin_CheckAuth(playerid, kAdminLevel_Moderator))
        return 1;

    if(QuantidadeCheckpointsMarcados == 0) return SendClientMessage(playerid, -1, "Sete os pontos primeiro.");
    
    AbrirInscricoesEvento();
    return 1;
}

CMD:participar(playerid, params[])
{
    if(!IniciandoEvento) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Nao ha convites de evento ativos.");

    if(ParticipandoEvento[playerid]) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: Voce ja esta no evento.");

    if(ContadorVagas >= MAX_VAGAS_EVENTO) 
        return SendClientMessage(playerid, -1, "{FF0000}[i]{FFFFFF}: O evento ja esta lotado.");

    ParticipandoEvento[playerid] = true;
    ContadorVagas++;
    Iter_Add(PlayersNoEvento, playerid);
    CheckpointEtapa[playerid] = 0;

    new string[128];
    format(string, sizeof(string), "{00FF00}[EVENTO] {FFFFFF}Voce entrou no evento! Vagas preenchidas: (%d/%d)", ContadorVagas, MAX_VAGAS_EVENTO);
    SendClientMessage(playerid, -1, string);

    if(ContadorVagas == MAX_VAGAS_EVENTO)
	{
    	KillTimer(TimerEsperaVisual);
  	  IniciarEventoLogica();
	}
    return 1;
}

//---------------------- LOGÍSTICA 

forward TimerContagemEspera();
public TimerContagemEspera()
{
    TempoEsperaContagem--;

    new string[32];
    format(string, sizeof(string), "~w~Iniciando em: ~y~%d", TempoEsperaContagem);

    foreach(new i : PlayersNoEvento)
    {
        GameTextForPlayer(i, string, 1100, 3);
    }

    if(TempoEsperaContagem <= 0)
    {
        KillTimer(TimerEsperaVisual);
        TempoEsperaEvento();
    }
    return 1;
}

forward TempoEsperaEvento();
public TempoEsperaEvento()
{
    if(IniciandoEvento && !EventoAtivo)
    {
        if(Iter_Count(PlayersNoEvento) < 1)
        {
            SendClientMessageToAll(-1, "[EVENTO] O evento de paraquedas foi cancelado por falta de participantes.");
            IniciandoEvento = false;
            Iter_Clear(PlayersNoEvento);
        }
        else
        {
            IniciarEventoLogica();
        }
    }
    return 1;
}

forward AbrirInscricoesEvento();
public AbrirInscricoesEvento()
{
    IniciandoEvento = true;
    ContadorVagas = 0;
    Iter_Clear(PlayersNoEvento);
    
    TempoEsperaContagem = 120;
    
    new string[144];
    format(string, sizeof(string), "{00FF00}[EVENTO] {FFFFFF}O evento %s começou! Valor: {00FF00}$%.0f. {FFFFFF}Digite {FFFF00}/participar", GetEventoNome(), PremioEvento);
    SendClientMessageToAll(-1, string);

    KillTimer(TimerEsperaVisual); 
    TimerEsperaVisual = SetTimer("TimerContagemEspera", 1000, true);
    return 1;
}

forward IniciarEventoLogica();
public IniciarEventoLogica()
{
    IniciandoEvento = false;
    EventoAtivo = true;
    
    KillTimer(TimerEventoVisual);
    TimerEventoVisual = SetTimer("AtualizarCronometroEvento", 1000, true);

    foreach(new i : PlayersNoEvento)
    {
        SetPlayerInterior(i, 0);
        SetPlayerVirtualWorld(i, 0);
        TogglePlayerControllable(i, false);
        SetTimerEx("DescongelarPlayerEvento", 5000, false, "i", i);

        switch(TipoEventoAtual)
        {
            case TIPO_EVENTO_PULA_PULA://Paraquedas
            {
                CheckpointEtapa[i] = 0; 
                CheckpointAtual[i] = 0;

                SetPlayerPos(i, 1869.0208, -1862.6899, 966.4348);
                GivePlayerWeapon(i, 46, 1); // Paraquedas
                
                SetPlayerRaceCheckpoint(i, 0, CheckpointsEvento[0][0], CheckpointsEvento[0][1], CheckpointsEvento[0][2], 0.0, 0.0, 0.0, 10.0);
                
                SendClientMessage(i, -1, "{00FF00}[EVENTO] {FFFFFF}Salto iniciado! Pouse no alvo para pontuar.");
            }

            case TIPO_EVENTO_ROUBO_FORTE:
            {
                SendClientMessage(i, -1, "{FFFFFF}[i] : SISTEMA EM DESENVOLVIMENTO");
            }

            case TIPO_EVENTO_DERBY:
            {
                SendClientMessage(i, -1, "{FFFFFF}[i] : SISTEMA EM DESENVOLVIMENTO");
            }
        }
    }
    return 1;
}

forward DescongelarPlayerEvento(playerid);
public DescongelarPlayerEvento(playerid)
{
	SetCameraBehindPlayer(playerid);
    TogglePlayerControllable(playerid, true);
    GameTextForPlayer(playerid, "~g~VAI! VAI! VAI!", 3000, 3);
    return 1;
}

forward AtualizarCronometroEvento();
public AtualizarCronometroEvento()
{
    TempoDuracaoEvento--;

    new string[32], minutos, segundos;
    minutos = TempoDuracaoEvento / 60;
    segundos = TempoDuracaoEvento % 60;

    format(string, sizeof(string), "~w~Tempo: ~r~%02d:%02d", minutos, segundos);

    foreach(new i : PlayersNoEvento)
    {
        GameTextForPlayer(i, string, 1100, 6); 
    }

    if(TempoDuracaoEvento <= 0)
    {
        KillTimer(TimerEventoVisual);
        FinalizarEventoPorTempo();
    }
    return 1;
}

forward FinalizarEventoPorTempo();
public FinalizarEventoPorTempo()
{
    if(EventoAtivo)
    {
        SendClientMessageToAll(-1, "[EVENTO] O tempo de 10 minutos acabou e ninguem venceu o evento.");
        LimparDadosEvento();
    }
    return 1;
}

forward FinalizarEventoComVencedor(winnerid);
public FinalizarEventoComVencedor(winnerid)
{
	if(TestandoRota[winnerid])
    {
        SendClientMessage(winnerid, -1, "{00FF00}[TESTE] {FFFFFF}Rota testada com sucesso! Use /abrurevento para os players.");
        TestandoRota[winnerid] = false;
        ParticipandoEvento[winnerid] = false;
        DisablePlayerRaceCheckpoint(winnerid);
        return 1;
    }
    
    new string[144], nome[MAX_PLAYER_NAME];
    GetPlayerName(winnerid, nome, sizeof(nome));

    format(string, sizeof(string), "{00FF00}[EVENTO] {FFFFFF}O jogador %s venceu a corrida e ganhou $%0.f!", nome, PremioEvento);
    SendClientMessageToAll(-1, string);

    PlayerPlaySound(winnerid, 1185, 0.0, 0.0, 0.0);
    SetTimerEx("PararMusicaVitoria", 8000, false, "i", winnerid);
	
    GivePlayerMoney(winnerid, floatround(PremioEvento));
    
    LimparDadosEvento();
    return 1;
}

forward PararMusicaVitoria(playerid);
public PararMusicaVitoria(playerid)
{
    PlayerPlaySound(playerid, 1098, 0.0, 0.0, 0.0); 
    return 1;
}

forward LimparDadosEvento();
public LimparDadosEvento()
{
    KillTimer(TimerEsperaVisual);
    KillTimer(TimerEventoVisual);
    TimerEsperaVisual = -1;
    TimerEventoVisual = -1;
	QuantidadeCheckpointsMarcados = 0;
	CriandoCheckpointsID = -1;

    foreach(new i : PlayersNoEvento)
    {
        if(VeiculoDoPlayer[i] != INVALID_VEHICLE_ID)
        {
            DestroyVehicle(VeiculoDoPlayer[i]);
            VeiculoDoPlayer[i] = INVALID_VEHICLE_ID;
        }

        ResetPlayerWeapons(i);
        ParticipandoEvento[i] = false;
        CheckpointEtapa[i] = 0;
        DisablePlayerRaceCheckpoint(i);
        KillTimer(TimerAbandono[i]);
        
        GameTextForPlayer(i, "~r~EVENTO ENCERRADO", 3000, 4);
    }

    EventoAtivo = false;
    IniciandoEvento = false;
    ContadorVagas = 0;
    Iter_Clear(PlayersNoEvento);
    
    SendClientMessageToAll(-1, "[EVENTO] O evento foi finalizado e os veiculos foram removidos.");
    return 1;
}

forward VerificarRetornoVeiculo(playerid);
public VerificarRetornoVeiculo(playerid)
{
    if(ParticipandoEvento[playerid] && EventoAtivo)
    {
        if(!IsPlayerInAnyVehicle(playerid) || GetPlayerVehicleID(playerid) != VeiculoDoPlayer[playerid])
        {
            SendClientMessage(playerid, -1, "{FF0000}[EVENTO] Voce foi desclassificado por ficar muito tempo fora do veiculo.");
            
            if(VeiculoDoPlayer[playerid] != INVALID_VEHICLE_ID)
            {
                DestroyVehicle(VeiculoDoPlayer[playerid]);
                VeiculoDoPlayer[playerid] = INVALID_VEHICLE_ID;
            }
            
            ParticipandoEvento[playerid] = false;
            DisablePlayerRaceCheckpoint(playerid);
            Iter_Remove(PlayersNoEvento, playerid);
            
            if(Iter_Count(PlayersNoEvento) == 0)
            {
                LimparDadosEvento();
            }
        }
    }
    return 1;
}

stock GetEventoNome()
{
    new name[32];
    switch(TipoEventoAtual)
    {
        case TIPO_EVENTO_PULA_PULA: name = "Pula-Pula";
        case TIPO_EVENTO_ROUBO_FORTE:   name = "Roubo ao Carro Forte";
        case TIPO_EVENTO_DERBY:      name = "Derby";
    }
    return name;
}

hook OnPlayerDisconnect(playerid, reason)
{
	if(CriandoCheckpointsID == playerid)
    {
        CriandoCheckpointsID = -1;
        QuantidadeCheckpointsMarcados = 0;
        IniciandoEvento = false;
        EventoAtivo = false;
        SendClientMessageToAll(-1, "{FFFF00}[EVENTO] {FFFFFF}A criação do evento foi cancelada porque o administrador desconectou.");
    }
	if(ParticipandoEvento[playerid])
    {
        if(VeiculoDoPlayer[playerid] != INVALID_VEHICLE_ID)
        {
            DestroyVehicle(VeiculoDoPlayer[playerid]);
            VeiculoDoPlayer[playerid] = INVALID_VEHICLE_ID;
        }
        
        KillTimer(TimerAbandono[playerid]);
        ParticipandoEvento[playerid] = false;
        Iter_Remove(PlayersNoEvento, playerid);
        
        if(Iter_Count(PlayersNoEvento) == 0 && (EventoAtivo || IniciandoEvento))
        {
            LimparDadosEvento();
        }
    }
	return 1;
}

hook OnPlayerDeath(playerid, killerid, WEAPON:reason)
{
	if(ParticipandoEvento[playerid])
    {
        SendClientMessage(playerid, -1, "[EVENTO] Voce morreu e foi desclassificado.");
        
        if(VeiculoDoPlayer[playerid] != INVALID_VEHICLE_ID)
        {
            DestroyVehicle(VeiculoDoPlayer[playerid]);
            VeiculoDoPlayer[playerid] = INVALID_VEHICLE_ID;
        }
        
        ParticipandoEvento[playerid] = false;
        DisablePlayerRaceCheckpoint(playerid);
        Iter_Remove(PlayersNoEvento, playerid);
        
        if(Iter_Count(PlayersNoEvento) == 0 && (EventoAtivo || IniciandoEvento))
        {
            LimparDadosEvento();
        }
    }
	return 1;
}

hook OnPlayerExitVehicle(playerid, vehicleid)
{
	if(ParticipandoEvento[playerid] && EventoAtivo)
    {
        if(vehicleid == VeiculoDoPlayer[playerid])
        {
            SendClientMessage(playerid, -1, "{FFFF00}[AVISO] Voce tem 30 segundos para voltar ao veiculo ou sera desclassificado!");
            
            KillTimer(TimerAbandono[playerid]);
            TimerAbandono[playerid] = SetTimerEx("VerificarRetornoVeiculo", 30000, false, "i", playerid);
        }
    }
	return 1;
}

public OnPlayerEnterRaceCheckpoint(playerid)
{
    if(!ParticipandoEvento[playerid]) return 0;

    if(TipoEventoAtual == TIPO_EVENTO_PULA_PULA)
    {
        if(CheckpointEtapa[playerid] == 0)
        {
            if(IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, -1, "[i] Voce ja esta em um veiculo!");
            
            new Float:x, Float:y, Float:z, Float:a;
            GetPlayerPos(playerid, x, y, z);
            GetPlayerFacingAngle(playerid, a);

            if(VeiculoDoPlayer[playerid] != INVALID_VEHICLE_ID) DestroyVehicle(VeiculoDoPlayer[playerid]);
			
            VeiculoDoPlayer[playerid] = CreateVehicle(ModeloVeiculoEvento, x, y, z, a, -1, -1, 0);
            Vehicle_DefaultData(VeiculoDoPlayer[playerid], ModeloVeiculoEvento);
			PutPlayerInVehicle(playerid, VeiculoDoPlayer[playerid], 0);
            
            CheckpointEtapa[playerid] = 1;
            CheckpointAtual[playerid] = 0;
            
            SendClientMessage(playerid, -1, "{00FF00}[EVENTO] {FFFFFF}Veiculo pego! Siga os checkpoints ate a vitoria.");
            
            SetPlayerRaceCheckpoint(playerid, 0, 
                CheckpointsEvento[0][0], CheckpointsEvento[0][1], CheckpointsEvento[0][2], 
                CheckpointsEvento[1][0], CheckpointsEvento[1][1], CheckpointsEvento[1][2], 8.0);
            return 1;
        }

        if(CheckpointEtapa[playerid] == 1)
        {
            new v = GetPlayerVehicleID(playerid);
            
            if(CheckpointAtual[playerid] == QuantidadeCheckpointsMarcados / 2) 
            {
                SetVehicleHealth(v, 1000.0);
                UpdateVehicleDamageStatus(v, 0, 0, 0, 0);
                GameTextForPlayer(playerid, "~g~VEICULO REPARADO", 3000, 3);
                PlayerPlaySound(playerid, 1133, 0.0, 0.0, 0.0);
            }

            if(CheckpointAtual[playerid] == QuantidadeCheckpointsMarcados - 2)
            {
                AddVehicleComponent(v, 1010);
                GameTextForPlayer(playerid, "~b~NITRO ATIVADO", 3000, 3);
                PlayerPlaySound(playerid, 1139, 0.0, 0.0, 0.0);
            }

            CheckpointAtual[playerid]++;
            
            if(CheckpointAtual[playerid] < QuantidadeCheckpointsMarcados)
            {
                new next = CheckpointAtual[playerid];
                new future = next + 1;

                if(future < QuantidadeCheckpointsMarcados)
                {
                    SetPlayerRaceCheckpoint(playerid, 0, 
                        CheckpointsEvento[next][0], CheckpointsEvento[next][1], CheckpointsEvento[next][2], 
                        CheckpointsEvento[future][0], CheckpointsEvento[future][1], CheckpointsEvento[future][2], 8.0);
                }
                else
                {
                    SetPlayerRaceCheckpoint(playerid, 1, 
                        CheckpointsEvento[next][0], CheckpointsEvento[next][1], CheckpointsEvento[next][2], 
                        0.0, 0.0, 0.0, 8.0);
                }
                PlayerPlaySound(playerid, 1138, 0.0, 0.0, 0.0);
            }
            else
            {
                FinalizarEventoComVencedor(playerid);
            }
            return 1;
        }
    }
    return 1;
}

hook OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
	if(dialogid == DIALOG_CRIAR_EVENTO)
    {
        if(!response) return (CriandoCheckpointsID = -1);

        TipoEventoAtual = e_TIPOS_EVENTO:listitem;

        switch(TipoEventoAtual)
        {
            case TIPO_EVENTO_PULA_PULA:
            {
                ShowPlayerDialog(playerid, DIALOG_CONFIG_EVENTO, DIALOG_STYLE_INPUT, "Configuração de Corrida", 
                    "Digite: [Valor] [ID Veículo] [Minutos] [Checkpoints]", "Criar", "Cancelar");
            }
            case TIPO_EVENTO_ROUBO_FORTE:
            {
				SendClientMessage(playerid, -1, "{FFFFFF}[i] : SISTEMA EM DESENVOLVIMENTO");
            }
            case TIPO_EVENTO_DERBY:
            {
                SendClientMessage(playerid, -1, "{FFFFFF}[i] : SISTEMA EM DESENVOLVIMENTO");
            }
        }
        return 1;
    }

    if(dialogid == DIALOG_CONFIG_EVENTO)
    {
    	if(!response)
        {
            CriandoCheckpointsID = -1;
            return 1;
        }
        
        new valor, idcarro, minutos, qtd_check;
        if(sscanf(inputtext, "iiii", valor, idcarro, minutos, qtd_check))
        {
            return ShowPlayerDialog(playerid, DIALOG_CONFIG_EVENTO, DIALOG_STYLE_INPUT, "Erro - Tente Novamente", 
                "Use o formato: [Valor] [ID Veículo] [Minutos] [Qtd Checkpoints]", "Criar", "Cancelar");
        }
		
		if(idcarro < 400 || idcarro > 611) {
    		return SendClientMessage(playerid, -1, "ID de veículo inválido! (400 a 611)");
		}
		if(minutos < 5 || minutos > 60) {
  		  return SendClientMessage(playerid, -1, "Tempo inválido! (5 a 60 minutos)");
		}

        if(qtd_check > MAX_CHECKPOINTS_EVENTO) qtd_check = MAX_CHECKPOINTS_EVENTO;
		
        PremioEvento = float(valor);
        ModeloVeiculoEvento = idcarro;
        TempoDuracaoEvento = minutos * 60;
        QuantidadeCheckpoints = qtd_check;
        
        CriandoCheckpointsID = playerid;
        QuantidadeCheckpointsMarcados = 0;
        SendClientMessage(playerid, -1, "{FFFF00}Vá até o local do Checkpoint 1 e use /setarpoint");
        return 1;
    }
	return 1;
}