stock GiveMoney(playerid, quantia)
{
    Dinheiro[playerid] += quantia;
    ResetPlayerMoney(playerid);       // Limpa o HUD para evitar bugs visuais
    GivePlayerMoney(playerid, Dinheiro[playerid]); // Seta o valor exato da sua variável
    return 1;
}
