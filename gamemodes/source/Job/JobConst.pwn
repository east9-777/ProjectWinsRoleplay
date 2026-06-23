/*
	!!!!!!!!!!!!!!!!! RECOMENDO LER NÃO KKKKKK !!!!!!!!!!!!!!!!!!!!!!!!!!!!
	
	
	EMPREGO DE CONSTRUÇÃO 
    • FUNÇÕES:
        - VAI TER DUAS FUNÇÕES NESSE EMPREGO
			- O PRIMEIRO É ONDE PLAYER VAI PEGAR UMA PA EM UMA LOCALIZAÇÃO E VAI FICAR BATENDO NA PAREDE POR 10 SEGUNDOS. TODAS AS VEZES QUE ELE FOR BATER A PA NA LOCALIZAÇÃO DE BATER, VAI TER UMA POSSIBILIDADE DA PA QUEBRAR(SUMIR DA MÃO DO PLAYER), POREM UMA POSSIBILIDADE MEDIANA.
        	- O SEGUNDO É ONDE O PLAYER VAI PEGAR UMA CAIXA E VAI DEIXA NO SEGUNDO ANDAR DA CONSTRUÇÃO. 
        - VAI TAMBÉM TER AS LOCALIZAÇÕES POR PLAYER PEGAR EMPREGO, BATER PONTO E PEGAR UNIFORME. 
    • ROTEIRO:
		- O PLAYER PEGAR O EMPREGO, DEPOIS APARECE UM CHECKPOINT NA LOCALIZAÇÃO DE BATER PONTO, DEPOIS APARECE OUTRO CHECKPOINT NA LOCALIZAÇÃO DE PEGAR UNIFORME. NAS LOCALIZAÇÕES DE PEGAR PA E DE PEGAR CAIXA PRA INICIAR FUNÇÃO, VAI TER UM PICKUP(NA DE BATER PONTO E PEGAR UNIFORME TAMBÉM VAI TER, MAS NAS FUNÇÃO NÃO VAI TER CHECKPOINT).
		- SE O PLAYER FOR ATE A PA E PEGAR UMA, VAI INICIAR A FUNÇÃO DE BATER ÁREA. ASSIM QUE ELE USAR O CMD, VAI TER UMA VERIFICAÇÃO SE PLAYER TRABALHA LA, SE BATEU PONTO E SE PEGOU O UNIFORME. SE TIVER TUDO OK, APARECE UMA PA NA MÃO DELE E UM CHECKPOINT NA LOCALIZAÇÃO DE BATER ÁREA. SEMPRE QUE ELE USAR O CMD PRA BATER ÁREA, VAI TER UMA VERIFICAÇÃO SE ELE JA TA BATENDO ÁREA E SE ELE TA COM UMA PA. QUANDO USAR O CMD DE BATER ÁREA E A VERIFICAÇÃO DE TUDO OK, VAI INICIAR UMA ANIMAÇÃO, E UMA POSSIBILIDADE DA PA DELE QUEBRAR E ELE TER QUE IR PEGAR OUTRA.AS ANIMAÇÃO DE BATER ÁREA DURA 5 SEGUNDOS SEMPRE QUE TERMINAR, O PLAYER GANHA 50 DE DINHEIRO. 
		- SE O PLAYER FOR NA FUNÇÃO DE PEGAR CAIXA, VAI INICIAR A FUNÇÃO DE CARREGAR PESO. ASSIM QUE ELE USAR O CMD PRA PEGAR AS CAIXAS, VAI TER AS VERIFICAÇÃO, SE ELE TRABALHAR LA, SE ELE BATEU O PONTO E PEGOU O UNIFORME. SE TIVER TUDO OK, APARECE UMA CAIXA NA MAO DELE E UMA CHECKPOINT NO SEGUNDO ANDAR, QUANDO ELE CHEGA LA, A CAIXA VAI SUMI DA MÃO DELE E ELE VAI GANHA 40 DE DINHEIRO. 
	• LOCALIZAÇÕES:
		- LOC PRA PEGAR EMPREGO: 1862.653076, -1323.932373, 13.546875
		- LOC PRA BATER PONTO: 1901.236694, -1298.125000, 13.525854
		- LOC PRA PEGAR UNIFORME: 1876.216552 -1313.483642 14.500373
		- LOC PRA PEGAR PA: 1898.337402,-1295.247436, 13.678119
		- LOC PRA BATER ÁREA: 1871.880004 -1299.564453 14.314885
		- LOC PRA PEGAR CAIXA: 1888.936279, -1315.186523 14.500373
		- LOC PRA ENTREGAR CAIXA: 1889.936401, -1322.979370, 19.492187

*/
#include <YSI\YSI_Coding\y_hooks>

#define QUEBRA_PA 30 // Chance em 100 da pá quebrar
#define SALARIO_PAJ 50
#define SALARIO_CAIXAJ 40

enum E_PLAYER_CONSTRUCAO {
    bool:pJobConst,
    bool:pBateuPonto,
    bool:pPegouUniforme,
    bool:pComPa,
    bool:pComCaixa,
    bool:pAnimando,
    pCheckPointStatus // 1: Ponto, 2: Uniforme, 3: Bater Área, 4: Entregar Caixa
}
new PlayerInfoConst[MAX_PLAYERS][E_PLAYER_CONSTRUCAO];

//ver se ja tem na sua gm Volts
new pCooldown[MAX_PLAYERS];

//
CMD:pegaremp(playerid) {
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1862.6530, -1323.9323, 13.5468)) 
        return SendClientMessage(playerid, -1, "[i]Voce nao esta no local de contratacao.");

    PlayerInfoConst[playerid][pJobConst] = true;
    PlayerInfoConst[playerid][pCheckPointStatus] = 1;
    SetPlayerCheckpoint(playerid, 1901.2366, -1298.1250, 13.5258, 2.0); // Bater Ponto
    SendClientMessage(playerid, -1, "[i]Voce agora e um construtor! Va ate o checkpoint para bater o ponto.");
    return 1;
}

CMD:baterponto(playerid) {
    if(!PlayerInfoConst[playerid][pJobConst]) return SendClientMessage(playerid, -1, "Voce nao trabalha aqui.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1901.2366, -1298.1250, 13.5258)) return 1;
	if(PlayerInfoConst[playerid][pBateuPonto] == false) {
 	   PlayerInfoConst[playerid][pBateuPonto] = true;
  	   PlayerInfoConst[playerid][pCheckPointStatus] = 2;
       DisablePlayerCheckpoint(playerid);
       SetPlayerCheckpoint(playerid, 1876.2165, -1313.4836, 14.5003, 2.0); // Uniforme
       SendClientMessage(playerid, -1, "[i]Ponto batido! Agora va pegar seu uniforme.");
    } else {
    	PlayerInfoConst[playerid][pBateuPonto] = false;
        PlayerInfoConst[playerid][pCheckPointStatus] = 0;
    	DisablePlayerCheckpoint(playerid);
    }
    return 1;
}

CMD:pegaruniforme(playerid) {
	if(!PlayerInfoConst[playerid][pJobConst]) return SendClientMessage(playerid, -1, "Voce nao trabalha aqui.");
    if(!PlayerInfoConst[playerid][pBateuPonto]) return 1;
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1876.2165, -1313.4836, 14.5003)) return 1;
	if(PlayerInfoConst[playerid][pPegouUniforme] == false) {
    	PlayerInfoConst[playerid][pPegouUniforme] = true;
    	//Volts adaptar isso caso queira
        SetPlayerSkin(playerid, 16); // Skin de operário
    	DisablePlayerCheckpoint(playerid);
        PlayerInfoConst[playerid][pCheckPointStatus] = 0;
    	SendClientMessage(playerid, -1, "[i]Uniforme equipado. Voce pode pegar a pa ou as caixas para trabalhar.");
    } else {
    	PlayerInfoConst[playerid][pPegouUniforme] = false;
    	//Esse tem que se adaptado pra voltar a skin do player anterior. Volts
        SetPlayerSkin(playerid, gPlayers[playerid][sPlayer_Skin]); // Skin padrao
    	DisablePlayerCheckpoint(playerid);
        PlayerInfoConst[playerid][pCheckPointStatus] = 0;
  }
    return 1;
}

// -------------------------- FUNÇÃO PRA QUEM PEGOU A PA

CMD:pegarpa(playerid) {
	if(!PlayerInfoConst[playerid][pJobConst]) return SendClientMessage(playerid, -1, "Voce nao trabalha aqui.");
    if(!PlayerInfoConst[playerid][pPegouUniforme]) return SendClientMessage(playerid, -1, "[i]Voce precisa estar uniformizado.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1898.3374, -1295.2474, 13.6781)) return 1;
	if(PlayerInfoConst[playerid][pComCaixa]) return SendClientMessage(playerid, -1, "[i]Largue a caixa primeiro.");
    if(PlayerInfoConst[playerid][pComPa] == false) {
		PlayerInfoConst[playerid][pComPa] = true;
		GivePlayerWeapon(playerid, 6, 1); 
        SetPlayerArmedWeapon(playerid, 6);
    	SetPlayerCheckpoint(playerid, 1871.8800, -1299.5644, 14.3148, 2.0);
    	PlayerInfoConst[playerid][pCheckPointStatus] = 3;
    	SendClientMessage(playerid, -1, "[i]Pa coletada! Va ate a parede sinalizada.");
    } else {
    	GivePlayerWeapon(playerid, 6, 0);
		DisablePlayerCheckpoint(playerid);
		PlayerInfoConst[playerid][pComPa] = false;
		PlayerInfoConst[playerid][pCheckPointStatus] = 0;
    }
    return 1;
}

CMD:baterarea(playerid) {
	if(!PlayerInfoConst[playerid][pJobConst]) return SendClientMessage(playerid, -1, "Voce nao trabalha aqui.");
	if(pCooldown[playerid] > gettime()) return SendClientMessage(playerid, -1, "Aguarde...");
    if(!PlayerInfoConst[playerid][pComPa]) return SendClientMessage(playerid, -1, "[i]Voce nao tem uma pa.");
    if(PlayerInfoConst[playerid][pAnimando]) return SendClientMessage(playerid, -1, "[i]Voce ja esta trabalhando.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1871.8800, -1299.5644, 14.3148)) return 1;

    PlayerInfoConst[playerid][pAnimando] = true;
    pCooldown[playerid] = gettime() + 5;
    ApplyAnimation(playerid, "BASEBALL", "Bat_1", 4.1, true, true, true, false, 5000, true);
    SetTimerEx("TerminarJobConst", 5000, false, "i", playerid);
    SendClientMessage(playerid, -1, "[i]Trabalhando...");
    return 1;
}

forward TerminarJobConst(playerid);
public TerminarJobConst(playerid) {
    PlayerInfoConst[playerid][pAnimando] = false;
    
    if(!IsPlayerInRangeOfPoint(playerid, 5.0, 1871.8800, -1299.5644, 14.3148)) {
        SendClientMessage(playerid, 0xFF0000FF, "[i] Voce se afastou muito da parede e parou de trabalhar!");
        ClearAnimations(playerid);
        return 1;
    }
    
    // Possibilidade mediana da pá quebrar (30%)
    if(random(100) < QUEBRA_PA) {
        PlayerInfoConst[playerid][pComPa] = false;
        GivePlayerWeapon(playerid, 6, 0);
        DisablePlayerCheckpoint(playerid);
        SendClientMessage(playerid, 0xFF0000FF, "Sua pa quebrou! Va buscar outra.");
        SetPlayerCheckpoint(playerid, 1898.3374, -1295.2474, 13.6781, 2.0);
		PlayerInfoConst[playerid][pCheckPointStatus] = 0;
    } else {
    	//Volts Adaptar isso aqui
    	GivePlayerMoney(playerid, SALARIO_PAJ);
        SendClientMessage(playerid, 0x00FF00FF, "[i] [FFFFFF]Servico concluido! Voce ganhou $50.");
    }
    ClearAnimations(playerid);
    return 1;
}

// ------------------ PRA QUEM PEGOU CAIXA

CMD:pegarcaixa(playerid) {
	if(!PlayerInfoConst[playerid][pJobConst]) return SendClientMessage(playerid, -1, "Voce nao trabalha aqui.");
    if(!PlayerInfoConst[playerid][pPegouUniforme]) return SendClientMessage(playerid, -1, "[i]Voce precisa estar uniformizado.");
    if(!IsPlayerInRangeOfPoint(playerid, 3.0, 1888.9362, -1315.1865, 14.5003)) return 1;
    if(PlayerInfoConst[playerid][pComPa]) return SendClientMessage(playerid, -1, "[i]Largue a pa primeiro.");
	if(PlayerInfoConst[playerid][pComCaixa] == false) {
		PlayerInfoConst[playerid][pComCaixa] = true;
    	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_CARRY); 
        SetPlayerAttachedObject(playerid, 4, 1221, 1, 0.2, 0.4, 0.0, 0.0, 20.0, 0.0);
    	SetPlayerCheckpoint(playerid, 1889.9364, -1322.9793, 19.4921, 2.0);
    	PlayerInfoConst[playerid][pCheckPointStatus] = 4;
    	ApplyAnimation(playerid, "CARRY", "crry_prcl", 4.1, true, true, true, true, 2, true);
        SendClientMessage(playerid, -1, "[i] Caixa pesada! Leve-a ate o segundo andar.");
    } else {
		PlayerInfoConst[playerid][pComCaixa] = false;
    	PlayerInfoConst[playerid][pCheckPointStatus] = 0;
    	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE); // Para de carregar
        RemovePlayerAttachedObject(playerid, 4);
		DisablePlayerCheckpoint(playerid);
	}
    return 1;
}

hook OnGameModeInit()
{
    // Emprego
    CreatePickup(1210, 1, 1862.6530, -1323.9323, 13.5468, -1); 
    Create3DTextLabel("Emprego de Construcao\n{FFFFFF}/pegaremp", 0xFFFF00FF, 1862.6530, -1323.9323, 13.5468, 10.0, 0, true);

    // Bater Ponto
    CreatePickup(1275, 1, 1901.2366, -1298.1250, 13.5258, -1);
    Create3DTextLabel("Bater Ponto\n{FFFFFF}/baterponto", 0x00FFFFFF, 1901.2366, -1298.1250, 13.5258, 10.0, 0, true);

    // Uniforme
    CreatePickup(1275, 1, 1876.2165, -1313.4836, 14.5003, -1);
    Create3DTextLabel("Pegar Uniforme\n{FFFFFF}/pegaruniforme", 0x00FF00FF, 1876.2165, -1313.4836, 14.5003, 10.0, 0, true);

    // Pegar Pá
    CreatePickup(18634, 1, 1898.3374, -1295.2474, 13.6781, -1);
    Create3DTextLabel("Ferramentas\n{FFFFFF}/pegarpa", 0xAAAAAAFF, 1898.3374, -1295.2474, 13.6781, 10.0, 0, true);

    // Pegar Caixa
    CreatePickup(1221, 1, 1888.9362, -1315.1865, 14.5003, -1);
    Create3DTextLabel("Estoque de Caixas\n{FFFFFF}/pegarcaixa", 0xFF8000FF, 1888.9362, -1315.1865, 14.5003, 10.0, 0, true);

    // Local de Bater na Parede
    Create3DTextLabel("Parede de Obra\n{FFFFFF}/baterarea", 0xFF0000FF, 1871.8800, -1299.5644, 14.3148, 10.0, 0, true);
	
	return 1;
}

hook OnPlayerConnect(playerid)
{
	//Volts Adaptar isso aqui
	PlayerInfoConst[playerid][pJobConst] = false;
    PlayerInfoConst[playerid][pBateuPonto] = false;
    PlayerInfoConst[playerid][pPegouUniforme] = false;
    PlayerInfoConst[playerid][pComPa] = false;
    PlayerInfoConst[playerid][pComCaixa] = false;
    PlayerInfoConst[playerid][pAnimando] = false;
    PlayerInfoConst[playerid][pCheckPointStatus] = 0;
	return 1;
}

hook OnPlayerDisconnect(playerid, reason)
{
	//Volts Adaptar isso aqui
	PlayerInfoConst[playerid][pComPa] = false;
	PlayerInfoConst[playerid][pComCaixa] = false;
	GivePlayerWeapon(playerid, 6, 0);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    RemovePlayerAttachedObject(playerid, 4);
	DisablePlayerCheckpoint(playerid);
	ClearAnimations(playerid);
	return 1;
}

hook OnPlayerDeath(playerid, killerid, WEAPON:reason)
{
	//Volts Adaptar isso aqui
	PlayerInfoConst[playerid][pComPa] = false;
	PlayerInfoConst[playerid][pComCaixa] = false;
	GivePlayerWeapon(playerid, 6, 0);
	SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
    RemovePlayerAttachedObject(playerid, 4);
	DisablePlayerCheckpoint(playerid);
	ClearAnimations(playerid);
	return 1;
}

hook OnPlayerEnterCheckpoint(playerid)
{
	//Volts Adaptar isso aqui
	if(PlayerInfoConst[playerid][pCheckPointStatus] == 4) { // Entregar Caixa
        PlayerInfoConst[playerid][pComCaixa] = false;
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE); // Para de carregar
        RemovePlayerAttachedObject(playerid, 4);
        ClearAnimations(playerid);
        DisablePlayerCheckpoint(playerid);
        PlayerInfoConst[playerid][pCheckPointStatus] = 0;
        GivePlayerMoney(playerid, SALARIO_CAIXAJ);
        SendClientMessage(playerid, 0x00FF00FF, "[i] [FFFFFF]Caixa entregue! Voce ganhou $40.");
    }
	return 1;
}
