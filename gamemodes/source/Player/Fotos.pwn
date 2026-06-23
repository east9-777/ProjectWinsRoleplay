#include <YSI\YSI_Coding\y_hooks>

stock bool:IsPlayerAimingAtPos(playerid, Float:tx, Float:ty, Float:tz, Float:accuracy = 0.98)
{
    new Float:cx, Float:cy, Float:cz;
    new Float:fx, Float:fy, Float:fz;
    
    GetPlayerCameraPos(playerid, cx, cy, cz);
    GetPlayerCameraFrontVector(playerid, fx, fy, fz);

    new Float:dx = tx - cx, Float:dy = ty - cy, Float:dz = tz - cz;
    new Float:mag = floatsqroot(dx*dx + dy*dy + dz*dz);
    
    if (mag <= 0.1) return false;

    dx /= mag; dy /= mag; dz /= mag;

    return ((fx * dx) + (fy * dy) + (fz * dz) >= accuracy);
}

hook OnPlayerWeaponShot(playerid, WEAPON:weaponid, BULLET_HIT_TYPE:hittype, hitid, Float:fX, Float:fY, Float:fZ)
{
    if (weaponid == WEAPON_CAMERA)
	{
   	 static lastShot[MAX_PLAYERS];
    	if (GetTickCount() - lastShot[playerid] < 1500) return 1;
    	lastShot[playerid] = GetTickCount();

    	new Float:cx, Float:cy, Float:cz;
    	GetPlayerCameraPos(playerid, cx, cy, cz);

    	new Float:x, Float:y, Float:z;
    	new msg[128], nome[MAX_PLAYER_NAME];
    	new Float:rx, Float:ry, Float:rz;

   	 new max_p = GetPlayerPoolSize();
   	 for (new i = 0; i <= max_p; i++)
  	  {
       	 if (!IsPlayerConnected(i) || i == playerid) continue;

        	GetPlayerPos(i, x, y, z);

       	 if (GetPlayerDistanceFromPoint(playerid, x, y, z) > 15.0) continue;
     	   if (!IsPlayerAimingAtPos(playerid, x, y, z, 0.98)) continue;

     	   if (CA_RayCastLine(cx, cy, cz, x, y, z + 0.7, rx, ry, rz) == 0)
     	   {
            	GetPlayerName(i, nome, sizeof(nome));
           	 format(msg, sizeof(msg), "Foto capturada: %s", nome);
           	 SendClientMessage(playerid, -1, msg);

           	 PlayerPlaySound(playerid, 1173, 0.0, 0.0, 0.0);
           	 return 1;
       	 }
   	 }

 	   new max_v = GetVehiclePoolSize();
   	 for (new v = 1; v <= max_v; v++)
   	 {
        	if (!IsValidVehicle(v)) continue;

        	GetVehiclePos(v, x, y, z);

      	  if (GetPlayerDistanceFromPoint(playerid, x, y, z) > 25.0) continue;
       	 if (!IsPlayerAimingAtPos(playerid, x, y, z, 0.96)) continue;

        	if (CA_RayCastLine(cx, cy, cz, x, y, z + 1.0, rx, ry, rz) == 0)
      	  {
         	   format(msg, sizeof(msg), "Foto capturada: Veículo ID %d", v);
          	  SendClientMessage(playerid, -1, msg);

           	 PlayerPlaySound(playerid, 1173, 0.0, 0.0, 0.0);
          	  return 1;
      	  }
   	 }
	}
    return 1;
}