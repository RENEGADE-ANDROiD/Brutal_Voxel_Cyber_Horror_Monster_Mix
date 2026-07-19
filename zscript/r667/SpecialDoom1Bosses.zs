Class CyberDemonBoss : Actor
{
int seeonce; //to check whether the player was seen once
int hc; //for max health
int mh; //to check max health once
int AttackChance;
int Anger;
int BossState;
Vector3 laserAimPoint;

int NumShots;
int NumShots1;
const ArenaRadius = 800; //The radius of the arena made of rocks.
Array <Actor> StoneBarrierArray;
Vector3 spawnpos;
Vector2 ofs;
string MonName;
int RandomIndex;


Default
{
  DamageFactor "BFG", 0.5;
  DamageFactor "Plasma", 0.75;
  DamageFactor "Disintegrate", 0.5;
  DamageFactor "GreenFire", 0.5;
  DamageFactor "SSG", 0.75;
  damagefactor "Fire", 0.75;
  damagefactor "Flames", 0.75;
  damagefactor "Burn", 0.75;
  DamageFactor "Freeze", 0.25;
  DamageFactor "Ice", 0.25;
  DamageFactor "Frost", 0.25;
  DamageFactor "PB_Shell", 0.05;
  DamageFactor "HexaAmmo", 0.05;
  DamageFactor "Blast", 0.75;
  DamageFactor "Cut", 0.75;
  DamageFactor "Explosive", 1.1;
  DamageFactor "HKFT", 0.05;
  DamageFactor "Decaptate", 5.0;
  DamageFactor "Avoid", 0.0;
  DamageFactor "killme", 0.0;
  DamageFactor "GibRemoving", 0.0;
  DamageFactor "TeleportRemover", 0.0;
  DamageFactor "CauseObjectsToSplash", 0.0;
  DamageFactor "Blackhole", 0.75;
  Tag "Baalgar Demon";
  SeeSound "TYRSEE";
  PainSound "TYRPAI";
  DeathSound "DSDKDIE";
  ActiveSound "TYRACT";
  Obituary "%o was destroyed by a Baalgar Demon.";
  +DONTRIP;
  +SOLID;
  +DONTHARMSPECIES;
  +THRUSPECIES;
  +BOSS;
  +BOSSDEATH;
  +FLOORCLIP;
  +NORADIUSDMG;
  +DONTMORPH;
  +NODAMAGETHRUST;
  +BUDDHA;
  Health 16000;
  //Health 160;
  DamageFactor "Crush", 20.0;
  MaxStepHeight 24;
  MaxDropOffHeight 32;
  Scale 2.4;
  Radius 60;
  Height 220;


  Speed 12;
  FastSpeed 32;
  Painchance 16;
  Mass 50000;
  MeleeRange 104;
  Translation "0:2=%[0,0,0]:[0.3,0.3,0.3]", "9:37=%[0,0,0]:[0.3,0.3,0.3]", "48:79=%[0,0,0]:[0.3,0.3,0.3]", "48:79=%[0,0,0]:[0.3,0.3,0.3]", "112:175=%[0,0,0]:[0.3,0.3,0.3]", "192:255=%[0,0,0]:[0.3,0.3,0.3]";
}

	override void Tick()
	{
		Super.Tick();
		if(BossState == 0 && Self.Health < 8000 && !InStateSequence(self.curstate, self.ResolveState("FalseDeath1")))
			{SetState(FindState("FalseDeath1"));}
		else return;
	}

// ==============================================================================================
// UNIVERSAL VOLUMETRIC LASER BEAM FUNCTION (A_CustomLaserAttack)
// Developer: Warcarlsson
//
// PARAMETER DESCRIPTION:
//
// 1. int damage 
//	The amount of damage dealt by the laser. If set to 0, the beam acts as a purely visual 
//	effect (perfect for laser sights and aiming phases).
//
// 2. double spawnofs_xy 
//	The horizontal offset for the beam's starting point relative to the monster's center. 
//	Positive values shift it to the right, negative values shift it to the left (e.g., for left-arm cannons).
//
// 3. double spawnofs_z 
//	The vertical offset for the beam's starting point relative to the monster's half-height (Height * 0.5).
//
// 4. double spawnofs_forward
//	The forward/backward offset for the beam's starting point relative to the monster.
//
// 5. class<Actor> beamtype 
//	The actor class used to render the body of the beam (e.g., "LaserBeamDot"). 
//	Mandatory parameter. It is highly recommended to use lightweight, animated actors with no collision.
//
// 6. class<Actor> pufftype 
//	The actor class spawned as an impact/spark effect (e.g., "BulletPuff" or "LaserWallExplosion").
//	Spawns on hit targets and the final wall.
//
// 7. double maxrange (Default: 2048)
//	The maximum attack range. Used as a limit for the line trace calculation if the target 
//	is visible but located very far away.
//
// 8. double rayLength (Default: 0)
//	Hard manual restriction for both collision and visual length. If greater than 0, it forcefully 
//	trims the max line trace distance. Essential for strict FPS optimization on massive slaughter maps.
//
// 9. double step (Default: 12.0)
//	The rendering step size along the beam in map units. Smaller values create a more solid 
//	and seamless laser look but spawn more actors. Optimal range: 12.0 - 16.0 for HD sprites.
//
// 10. double beamWidth (Default: 0.0)
//	The visual width of the beam. Controls the random particle spread radius away from the central axis. 
//	If set to 0.0, the particles will form a perfectly straight, solid line.
//
// 11. double collisionWidth (Default: 4.0)
//	The physical collision radius of the beam. Converts the laser from a 1-pixel line into a honest 3D 
//	volumetric cylinder, making wide beams much harder for the player to dodge.
//
// 12. int laserLevel (Default: 1)
//	 The laser's power and piercing behavior mode:
//	 Level 1: Standard laser. Stops at the very first solid obstacle, wall, or enemy.
//	 Level 2: Piercing rail-gun. Penetrates all standard shootable enemies up to the wall, but gets 
//				completely blocked (shortened) by heavy targets with the +DONTRIP flag.
//
// 13. String decalName (Default: "None")
//	 The string name of the decal (burn mark on the wall), such as "PlasmaScorch". 
//	 If set to "None", no decal will be applied upon hitting a wall.
//
// 14. Name dmgType (Default: "Normal")
//	 The damage type name (e.g., 'Fire', 'Electric', 'Plasma'). Allows triggering specific pain 
//	 and death states (e.g., Death.Fire) on affected targets.
//
// 15. bool damageGhost (Default: false)
//	 Permission flag. If set to true, the laser will damage targets with the +GHOST flag (wraiths/spirits).
//
// 16. bool damageThru (Default: false)
//	 Permission flag. If set to true, the laser can damage targets with the +THRUACTORS flag.
//
// 17. Vector3 staticTargetPos (Default: (0,0,0))
//	 A fixed 3D coordinate point in space. If set, the laser will lock onto this exact position 
//	 instead of tracking the live player target. Ideal for delayed "telegraphed" heavy attacks.
// ==============================================================================================

void A_CustomLaserAttack(int damage, double spawnofs_xy, double spawnofs_z, double spawnofs_forward, class<Actor> beamtype, class<Actor> pufftype, double maxrange = 2048, double rayLength = 0, double step = 12.0, double beamWidth = 0.0, double collisionWidth = 4.0, int laserLevel = 1, String decalName = "None", Name dmgType = "Normal", bool damageGhost = false, bool damageThru = false, Vector3 staticTargetPos = (-999999,-999999,-999999))
{
	if (!target) return;

	// 0. Only face the target if staticTargetPos is our default "empty" vector
	if (staticTargetPos == (-999999,-999999,-999999))
	{
		A_FaceTarget();
	}

	// FIX 1: Safely disable shooter's collision BEFORE the trace to prevent self-hitting.
	bool oldShootable = bShootable;
	bShootable = false;

	// 1. Calculate the starting spawn position with offsets
	double cosA = cos(angle);
	double sinA = sin(angle);
	double cosA90 = cos(angle - 90);
	double sinA90 = sin(angle - 90);

	Vector3 spawnPos = pos + (
		(cosA90 * spawnofs_xy) + (cosA * spawnofs_forward), 
		(sinA90 * spawnofs_xy) + (sinA * spawnofs_forward), 
		(Height * 0.5) + spawnofs_z
	);

	// 2. Calculate the direction vector towards the target
	Vector3 finalTargetPos = (staticTargetPos != (-999999,-999999,-999999)) ? staticTargetPos : (target.pos + (0, 0, target.Height * 0.6));
	
	Vector3 aimDir = finalTargetPos - spawnPos;
	double distToTarget = aimDir.Length();
	
	double currentMaxRange = (rayLength > 0) ? rayLength : maxrange;

	if (distToTarget <= 0) 
	{
		bShootable = oldShootable;
		return;
	}
	aimDir /= distToTarget; // Normalize vector

	double aimPitch = -asin(aimDir.z);
	double aimYaw = atan2(aimDir.y, aimDir.x);

	double finalDist = currentMaxRange; 
	FLineTraceData trace;

	double oldPitch = pitch;
	double oldAngle = angle;

	// FIX 2: Force BOTH modes to use TRF_THRUACTORS (8) + TRF_ABSPOSITION (1) = 9
	// This allows LineTrace to always find the actual wall behind the players,
	// preventing diagonal offset bugs from cutting off the laser length early!
	int traceFlags = 9;

	LineTrace(aimYaw, currentMaxRange, aimPitch, traceFlags, spawnPos.z, spawnPos.x, spawnPos.y, trace);
	finalDist = trace.Distance;

	// =========================================================================
	// 3. Volumetric scan (RUNS ALWAYS, EVEN WITH 0 DAMAGE, FOR VISUAL CLIPPING)
	// =========================================================================
	double checkRadius = (collisionWidth > 0.0) ? collisionWidth : 4.0;
	
	Actor closestTarget = null;
	double closestDist = finalDist;
	
	Actor dontRipBlocker = null;
	double dontRipDist = finalDist;

	// Scan for targets to calculate beam shortening (finalDist) for ALL lasers
	ThinkerIterator it = ThinkerIterator.Create("Actor");
	Actor a;
	while ((a = Actor(it.Next())) != null)
	{
		if (!a.bShootable || a == self) continue; 
		if (a.bGhost && !damageGhost) continue;
		if (a.bThruActors && !damageThru) continue;

		Vector3 actorCenter = a.pos + (0, 0, a.Height * 0.5);
		Vector3 crossVec = (actorCenter - spawnPos) cross aimDir;
		double distanceToBeam = crossVec.Length();

		if (distanceToBeam <= (a.radius + checkRadius))
		{
			double currentActorDist = (a.pos - spawnPos).Length();
			
			if (currentActorDist <= (finalDist + 16.0))
			{
				if (laserLevel >= 2)
				{
					if (a.bDontRip)
					{
						if (currentActorDist < dontRipDist)
						{
							dontRipDist = currentActorDist;
							dontRipBlocker = a;
						}
					}
				}
				else if (currentActorDist < closestDist)
				{
					closestDist = currentActorDist;
					closestTarget = a;
				}
			}
		}
	}

	// Apply strict visual cutoff lengths before damage execution
	if (laserLevel >= 2 && dontRipBlocker != null)
	{
		finalDist = dontRipDist;
	}
	else if (laserLevel <= 1 && closestTarget != null)
	{
		finalDist = closestDist;
	}

	// =========================================================================
	// 3b. Damage execution pass (ONLY runs if damage is actually greater than 0)
	// =========================================================================
	if (damage > 0)
	{
		// Mode 2: Piercing rail-gun logic (Deals damage to everyone up to finalDist)
		if (laserLevel >= 2)
		{
			it = ThinkerIterator.Create("Actor");
			while ((a = Actor(it.Next())) != null)
			{
				if (!a.bShootable || a == self) continue; 
				if (a.bGhost && !damageGhost) continue;
				if (a.bThruActors && !damageThru) continue;

				Vector3 actorCenter = a.pos + (0, 0, a.Height * 0.5);
				Vector3 crossVec = (actorCenter - spawnPos) cross aimDir;
				double distanceToBeam = crossVec.Length();

				if (distanceToBeam <= (a.radius + checkRadius))
				{
					double currentActorDist = (a.pos - spawnPos).Length();
					if (currentActorDist <= (finalDist + 16.0))
					{
						a.DamageMobj(self, self, damage, dmgType);
						
						if (pufftype) 
						{
							Actor fx = Spawn(pufftype, actorCenter);
							if (fx) fx.target = self;
						}
					}
				}
			}
		}
		// Mode 1: Standard laser logic (Deals damage strictly to closestTarget)
		else if (laserLevel <= 1 && closestTarget != null)
		{
			closestTarget.DamageMobj(self, self, damage, dmgType);
			
			if (pufftype) 
			{
				Actor fx = Spawn(pufftype, closestTarget.pos + (0, 0, closestTarget.Height * 0.5));
				if (fx) fx.target = self;
			}
		}

		// Environmental effects triggers (decals/puffs on the back walls)
		bool blockedByActor = (laserLevel <= 1 && closestTarget != null) || (laserLevel >= 2 && dontRipBlocker != null);

		if (!blockedByActor && trace.HitType != trace.TRACE_HitNone && trace.HitType != trace.TRACE_HitActor)
		{
			if (decalName != "None")
			{
				Vector3 bulletSpawnPos = trace.HitLocation - (aimDir * 8.0);
				Actor proj = Spawn("CyberDemonBossLaserDecalProjectile", bulletSpawnPos);
				if (proj)
				{
					proj.target = self; 
					proj.angle = aimYaw; 
					proj.pitch = aimPitch;
					
					CyberDemonBossLaserDecalProjectile decalProj = CyberDemonBossLaserDecalProjectile(proj);
					if (decalProj) decalProj.targetDecal = decalName; 
					proj.vel = aimDir * proj.Speed;
				}
			}

			if (pufftype)
			{
				Vector3 visualHitLocation = trace.HitLocation - (aimDir * 4.0);
				Actor fx = Spawn(pufftype, visualHitLocation);
				if (fx) fx.target = self;
			}
		}
	}

	// Restore original monster angles and original shootable state
	angle = oldAngle;
	pitch = oldPitch;
	bShootable = oldShootable;

	// 4. Beam particle rendering
	if (beamtype != null)
	{
		Vector3 rightVec = (cosA90, sinA90, 0);
		Vector3 upVec = (0, 0, 1.0); 

		for (double d = 0; d < finalDist; d += step)
		{
			Vector3 particlePos = spawnPos + aimDir * d;

			if (beamWidth > 0.0)
			{
				double randomSpreadX = FRandom[LaserSpread](-beamWidth, beamWidth);
				double randomSpreadY = FRandom[LaserSpread](-beamWidth, beamWidth);
				particlePos += rightVec * randomSpreadX + upVec * randomSpreadY;
			}
			
			Actor laserDot = Spawn(beamtype, particlePos);
			if (laserDot)
			{
				laserDot.bNoGravity = true;
				laserDot.bSolid = false;
			}
		}
	}
}
// ==============================================================================================

void AngryAttack()
{
	if(Self.Health > 0 && target && target.Health > 0 && CheckSight(target) && hc == 1)
		{
		Anger = 128-((mh-(mh-self.health))*0.128);
		if (Anger > 128) {anger = 128;}
		AttackChance = random(0,256);
		if ( Anger >= AttackChance && CybDist(self, target) > self.MeleeRange )
			{SetState(FindState("Missile"));}
		else if ( Anger >= AttackChance && CybDist(self, target) < self.MeleeRange )
			{SetState(FindState("Melee"));}
		else return;
		}
}

Void RockCircle()
{
	ofs = self.RotateVector((10, 0), self.angle);
	spawnpos = self.Vec3Offset(ofs.x, ofs.y, 45);
	spawnpos = self.Vec3Offset(ofs.x, ofs.y, 5);
	if (target)
		{
				//ArenaRadius = 800;
				SpawnRockBarrier("CyberDemonBossHolder", ArenaRadius);
		}
}


Void SpawnRockBarrier(string StoneName, int dist)
{
	float cr = 2*3.14159*dist; //circumference
	float RCount = int(cr/50); //Total number of barriers. The diameter of the barrier is 50
	float ang = 360/RCount;
	for (int i = 0; i < 360; i = i + ang)
	{
		Vector2 StoneOfs = RotateVector((dist, 0), self.angle + i);
		Vector3 StoneSpawnpos = Vec3Offset(StoneOfs.x, StoneOfs.y, 5);
		Actor Stone = Spawn(StoneName, StoneSpawnpos);
		StoneBarrierArray.Push(Stone);
		Stone.master = self;
	}
}

double CybDist(actor a, actor b)
{
	double d = 0;
		if (a && b)
		{
			d = a.Distance3D(b);
		}
	else 
		{
			d = 0;
		}
	return d;
}

	States
	{

	Death.Crucible:
		TNT1 A 0;
	Goto Death.Cut;

	FalseDeath1:
		TNT1 A 0;
		TNT1 A 0
		{		
				for (int i = 0; i < StoneBarrierArray.Size(); i++)
					{
					let Stone = StoneBarrierArray[i];
					if (Stone)
					{Stone.DamageMobj(self, self, Stone.health, "inv", DMG_FOILINVUL);}
					}
		}
		TNT1 A 0 A_StartSound("TYRDIE", CHAN_BODY);
		TNT1 A 0 A_ScaleVelocity(0);
		TNT1 A 0 {bINVULNERABLE = true; bSOLID = false; bSHOOTABLE = false; bNOTARGET = false;}
		HIBD QR 8;
		TNT1 A 0 {Height = 25;}
		HIBD ST 8;
		TNT1 A 0 Radius_Quake (6, 25, 0, 22, 0);
		//TNT1 A 0 A_StartSound("Corpse/Fall",CHAN_6);
		TNT1 A 0 A_SpawnItemEx("CyberStepAttack",0,0,5,0,0,0);
		TNT1 A 0 A_StartSound("CLAP", CHAN_BODY, CHANF_OVERLAP);
		TNT1 AAAAAAAAAAAA 0 A_SpawnProjectile("HugeWallChunk",0,0,random(0,360),2,random(-40,40));
		TNT1 AAAAAAAAAAAA 0 A_SpawnProjectile("BigWallChunk",0,0,random(0,360),2,random(-40,40));
		HIBD V 105;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossLightningStrike", 0, 0, 0, CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, 0);
		HIBD V 70;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossLightningStrike", 0, 0, 0, CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, 0);
		HIBD V 35;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossLightningStrike", 0, 0, 0, CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, 0);
		HIBD V 15;
		HIBD XY 10;
		HIBR SRQL 5 A_FaceTarget;
		TNT1 A 0 {Height = 220;}
		TNT1 A 0 A_FaceTarget;
		TNT1 A 0 {bINVULNERABLE = false; bSOLID = true; bSHOOTABLE = true; bNOTARGET = false;}
		TNT1 A 0
			{
			BossState = 1;
			Health = 8000;
			bBUDDHA = false;
			bNOPAIN = true;
			}
	Goto See;


	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(hc == 1, "SpawnLoop");
		TNT1 A 0 {mh = self.health; hc = 1;}
		//TNT1 A 0 {Console.Printf("Max health: %f", mh);}
	SpawnLoop:
		HIBR A 10 A_Look;
	Loop;

	See:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(SeeOnce == 1, "See2");
		TNT1 A 0 A_StopSound();
		HIBR H 1 Bright A_FaceTarget;
		HIBR HI 5 Bright;
		TNT1 A 0 A_SpawnProjectile("CyberStomp",0,-40,0,0);
	SeeOnceContinue:
		TNT1 A 0 A_StartSound("TYRSEE", 1);
		HIBR JKJKJKJK 6 Bright;
		HIBR L 4 Bright;
		TNT1 A 0 {SeeOnce = 1;}
	Goto See2;

	See2:
		TNT1 A 0;
		TNT1 A 0 AngryAttack();
		TNT1 A 0 A_StartSound("PKKROK", CHAN_BODY, CHANF_OVERLAP);
		HIBR B 2 Bright A_Chase;
		HIBR B 3 Bright A_Chase;
		HIBR B 2 Bright A_Chase;
		HIBR B 3 Bright A_Chase;
		HIBR C 2 Bright A_Chase;
		HIBR C 3 Bright A_Chase;
		HIBR C 2 Bright A_Chase;
		HIBR C 3 Bright A_Chase;
		TNT1 A 0 A_StartSound("PKKROK", CHAN_BODY, CHANF_OVERLAP);
		HIBR D 2 Bright A_Chase;
		HIBR D 3 Bright A_Chase;
		HIBR D 2 Bright A_Chase;
		HIBR D 3 Bright A_Chase;
		HIBR E 2 Bright A_Chase;
		HIBR E 3 Bright A_Chase;
		HIBR E 2 Bright A_Chase;
		HIBR E 3 Bright A_Chase;
	Loop;

	Pain:
		HIBR V 10 Bright A_Pain;
	Goto See2;

	Missile:
		TNT1 A 0 A_JumpIfCloser(ArenaRadius-100, 2);
		TNT1 A 0 A_Jump(256, "CybRockets", "Ram");
		TNT1 A 0 A_Jump(256, "CybRockets", "Ram", "Barrier", "Bombardment", "LaserAttack");
	MissileNoRam:
		TNT1 A 0;
		TNT1 A 0 A_Jump(256, "CybRockets", "Barrier", "Bombardment", "LaserAttack");

	LaserAttack:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(BossState == 1, "LaserAttack2");
		TNT1 A 0 { NumShots = 35; }
		TNT1 A 0 A_StartSound("TYRRBE",CHAN_6);
	LaserAttackTracking:
		TNT1 A 0 A_FaceTarget;
		TNT1 A 0 
		{
			if (target)
			{
				laserAimPoint = target.pos + (0, 0, target.Height * 0.6);
			}
		}
		TNT1 A 0
			{
			A_SpawnItemEx("CyberDemonBossLaserChargeEffect", 130, -45, 110);
			A_SpawnItemEx("CyberDemonBossLaserChargeSpark", 130, -45, 110);
			}
		HIBR F 2 Bright A_CustomLaserAttack(0, -60, 35, 0, "CyberDemonBossedAimDot", "None", 2048, 2048, 12.0, 5.0, 15.0, 1, "None", "Normal", false, false, laserAimPoint);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "LaserAttackTracking");
		TNT1 A 0 { NumShots = 5; }
	LaserAttackLockOn:
		TNT1 A 0
			{
			A_SpawnItemEx("CyberDemonBossLaserChargeEffect", 130, -45, 110);
			A_SpawnItemEx("CyberDemonBossLaserChargeSpark", 130, -45, 110);
			}
		HIBR F 2 Bright A_CustomLaserAttack(0, -60, 35, 0, "CyberDemonBossedAimDot", "None", 2048, 2048, 12.0, 0.0, 15.0, 1, "None", "Normal", false, false, laserAimPoint);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "LaserAttackLockOn");

	LaserAttackShot:
		TNT1 A 0 A_JumpIf(CybDist(self, target) > 2048, "CybRockets");
		TNT1 A 0 A_StartSound("TYRRFI",CHAN_6, CHANF_OVERLAP);
		HIBR G 6 Bright A_CustomLaserAttack(70, -60, 35, 0, "CyberDemonBossLaserFXSmall", "CyberDemonBossLaserExplosionSmall", 2048, 2048, 8.0, 0.0, 15.0, 1, "Scorch", "Fire", false, false, laserAimPoint);
		HIBR F 6 Bright;
	Goto See2;


	LaserAttack2:
		TNT1 A 0;
		TNT1 A 0 { NumShots = 35; }
		TNT1 A 0 A_StartSound("TYRRCH",CHAN_6, CHANF_OVERLAP);
	LaserAttackTracking2:
		TNT1 A 0 A_FaceTarget;
		TNT1 A 0 
		{
			if (target)
			{
				laserAimPoint = target.pos + (0, 0, target.Height * 0.6);
			}
		}
		TNT1 A 0
			{
			A_SpawnItemEx("CyberDemonBossLaserChargeEffect", 130, -45, 110);
			A_SpawnItemEx("CyberDemonBossLaserChargeSpark", 130, -45, 110);
			}
		HIBR F 2 Bright A_CustomLaserAttack(0, -60, 35, 0, "CyberDemonBossedAimDot", "None", 2048, 2048, 12.0, 0.0, 15.0, 2, "None", "Normal", false, false, laserAimPoint);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "LaserAttackTracking2");
		TNT1 A 0 { NumShots = 5; }
	LaserAttackLockOn2:
		TNT1 A 0 A_FaceTarget;
		TNT1 A 0 
		{
			if (target)
			{
				laserAimPoint = target.pos + (0, 0, target.Height * 0.6);
			}
		}
		TNT1 A 0
			{
			A_SpawnItemEx("CyberDemonBossLaserChargeEffect", 130, -45, 110);
			A_SpawnItemEx("CyberDemonBossLaserChargeSpark", 130, -45, 110);
			}
		HIBR F 2 Bright A_CustomLaserAttack(0, -60, 35, 0, "CyberDemonBossedAimDot", "None", 2048, 2048, 12.0, 0.0, 15.0, 1, "None", "Normal", false, false, laserAimPoint);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "LaserAttackLockOn2");


	LaserAttackShot2:
		TNT1 A 0 A_FaceTarget;
		TNT1 A 0 
		{
			if (target)
			{
				laserAimPoint = target.pos + (0, 0, target.Height * 0.6);
			}
		}
		TNT1 A 0 A_JumpIf(CybDist(self, target) > 2048, "CybRockets");
		TNT1 A 0 A_StartSound("TYRRFI2",CHAN_6, CHANF_OVERLAP);
		HIBR G 6 Bright A_CustomLaserAttack(90, -60, 35, 0, "CyberDemonBossLaserFXBig", "CyberDemonBossLaserExplosionBig", 2048, 2048, 8.0, 0.0, 16.0, 2, "Scorch", "Fire", false, false, laserAimPoint);
		HIBR F 6 Bright;
	Goto See2;

	CybRockets:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(BossState == 1, "CybRockets2");
		TNT1 A 0 { NumShots = random(4,6); }
	CybRocketsContinue:
		HIBR F 8 Bright A_FaceTarget;
		TNT1 A 0 A_StartSound("TYRFIR", CHAN_6, CHANF_OVERLAP);
		HIBR G 6 Bright A_SpawnProjectile("FastCyberBalls",140,-50,0,0);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "CybRocketsContinue");
		HIBR F 6 Bright A_FaceTarget;
	Goto See2;

	CybRockets2:
		TNT1 A 0;
		TNT1 A 0 { NumShots = random(4,6); }
	CybRockets2Continue:
		HIBR F 6 Bright A_FaceTarget;
		TNT1 A 0 A_StartSound("TYRFIR", CHAN_6, CHANF_OVERLAP);
		HIBR G 4 Bright A_SpawnProjectile("FastCyberBalls",140,-50,0,0);
		TNT1 A 0 { NumShots--; }
		TNT1 A 0 A_JumpIf(NumShots > 0, "CybRockets2Continue");
		HIBR F 4 Bright A_FaceTarget;
	Goto See2;

	Barrier:
		TNT1 A 0;
		TNT1 A 0 A_StopSound();
		TNT1 A 0 {bNOPAIN = 1; bNOTARGETSWITCH = 1;}
		HIBR H 1 Bright A_FaceTarget;
		HIBR HI 5 Bright;
	BarrierContinue:
		TNT1 A 0 A_SpawnProjectile("CyberStomp",0,-40,0,0);
		TNT1 A 0 A_JumpIfCloser(ArenaRadius-100, 2);
		TNT1 A 0 A_Jump(256, "BombardmentContinue0");
		TNT1 A 0 RockCircle();
		//TNT1 A 0 A_StartSound("TYRSEE", 1);
		HIBR JK 6 Bright A_FaceTarget;
		HIBR L 6 Bright A_FaceTarget;

	BarrierMissiles:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(BossState == 1, "BarrierMissiles2");
		TNT1 A 0 {NumShots = random(5,7);}
	BarrierMissilesContinue:
		TNT1 A 0;
		TNT1 A 0 {if (!target || target.health <= 0) {SetState(FindState("BarrierEnd"));}}
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 22, 180, 230);
		HIBR M 4 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 107, 110, 150);
		HIBR N 4 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 80, 10, 100);
		HIBR O 4 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossWave",100,0,random(-1,1),CMF_OFFSETPITCH,random(-1,1));
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 15, 70, 100);
		HIBR P 4 Bright A_FaceTarget;
		TNT1 A 0 {NumShots--;}
		TNT1 A 0 A_CheckSight("BarrierEnd");
		HIBR P 12 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 80, 10, 100);
		HIBR O 4 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossWave",100,0,random(-1,1),CMF_OFFSETPITCH,random(-1,1));
		TNT1 A 0 {NumShots--;}
		TNT1 A 0 A_CheckSight("BarrierEnd");
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 107, 110, 150);
		HIBR N 4 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 22, 180, 230);
		HIBR M 4 Bright A_FaceTarget;
		TNT1 A 0 A_JumpIf(NumShots>0, "BarrierMissilesContinue");
		TNT1 A 0 A_Jump(256, "BarrierEnd");

	BarrierMissiles2:
		TNT1 A 0;
		TNT1 A 0 {NumShots = random(5,7);}
	BarrierMissiles2Continue:
		TNT1 A 0;
		TNT1 A 0 {if (!target || target.health <= 0) {SetState(FindState("BarrierEnd"));}}
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 22, 180, 230);
		HIBR M 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 107, 110, 150);
		HIBR N 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 80, 10, 100);
		HIBR O 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossWave",100,0,random(-1,1),CMF_OFFSETPITCH,random(-1,1));
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 15, 70, 100);
		HIBR P 3 Bright A_FaceTarget;
		TNT1 A 0 {NumShots--;}
		TNT1 A 0 A_CheckSight("BarrierEnd");
		HIBR P 10 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 80, 10, 100);
		HIBR O 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnProjectile("CyberDemonBossWave",100,0,random(-1,1),CMF_OFFSETPITCH,random(-1,1));
		TNT1 A 0 {NumShots--;}
		TNT1 A 0 A_CheckSight("BarrierEnd");
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 107, 110, 150);
		HIBR N 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossWaveArmSpark", 22, 180, 230);
		HIBR M 3 Bright A_FaceTarget;
		TNT1 A 0 A_JumpIf(NumShots>0, "BarrierMissiles2Continue");
		TNT1 A 0 A_Jump(256, "BarrierEnd");

	BarrierEnd:
		HIBR L 6 Bright A_FaceTarget;
		TNT1 A 0 {if (BossState==0) {bNOPAIN=0;}}
		TNT1 A 0 {bNOTARGETSWITCH = 0;}
		TNT1 A 0
		{		
				for (int i = 0; i < StoneBarrierArray.Size(); i++)
					{
					let Stone = StoneBarrierArray[i];
					if (Stone)
					{Stone.DamageMobj(self, self, Stone.health, "inv", DMG_FOILINVUL);}
					}
		}

	Goto See2;

	Bombardment:
		TNT1 A 0;
		TNT1 A 0 A_StopSound();
		TNT1 A 0 A_FaceTarget;
		HIBR L 6 Bright A_FaceTarget;
	BombardmentContinue0:
		TNT1 A 0;
		TNT1 A 0 A_JumpIf(BossState == 1, "Bombardment2Continue0");
		TNT1 A 0 {NumShots = random(15,20);}
		TNT1 A 0 {NumShots1 = 0;}
	BombardmentContinue:
		HIBR J 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossocketRainUpwards", 0,0,200, frandom(5.0,-5.0),frandom(5.0,-5.0),20, 0,SXF_SETMASTER|SXF_NOCHECKPOSITION);
		TNT1 A 0 {NumShots--; NumShots1++;}
		TNT1 A 0 A_JumpIf(NumShots>0, "BombardmentContinue");
		HIBR K 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossocketRainUpwards", 0,0,200, frandom(5.0,-5.0),frandom(5.0,-5.0),20, 0,SXF_SETMASTER|SXF_NOCHECKPOSITION);
		TNT1 A 0 {NumShots--; NumShots1++;}
		TNT1 A 0 A_JumpIf(NumShots>0, "BombardmentContinue");
	BombardmentEnd:
		HIBR L 6 Bright A_FaceTarget;
	BombardmentEndContinue:
		TNT1 A 0 A_VileTarget("CyberDemonBossGroundTargetSpawner");
		TNT1 A 0 {NumShots1--;}
		TNT1 A 0 A_JumpIf(NumShots1>0, "BombardmentEndContinue");
	Goto See2;


	Bombardment2Continue0:
		TNT1 A 0 {NumShots = random(17,20);}
		TNT1 A 0 {NumShots1 = 0;}
	Bombardment2Continue:
		HIBR J 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossocketRainUpwards", 0,0,200, frandom(5.0,-5.0),frandom(5.0,-5.0),20, 0,SXF_SETMASTER|SXF_NOCHECKPOSITION);
		TNT1 A 0 {NumShots--; NumShots1++;}
		TNT1 A 0 A_JumpIf(NumShots>0, "Bombardment2Continue");
		HIBR K 3 Bright A_FaceTarget;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossocketRainUpwards", 0,0,200, frandom(5.0,-5.0),frandom(5.0,-5.0),20, 0,SXF_SETMASTER|SXF_NOCHECKPOSITION);
		TNT1 A 0 {NumShots--; NumShots1++;}
		TNT1 A 0 A_JumpIf(NumShots>0, "Bombardment2Continue");
	Bombardment2End:
		HIBR L 6 Bright A_FaceTarget;
	BombardmentEnd2Continue:
		TNT1 A 0 A_VileTarget("CyberDemonBossGroundTargetSpawner2");
		TNT1 A 0 {NumShots1--;}
		TNT1 A 0 A_JumpIf(NumShots1>0, "BombardmentEnd2Continue");
	Goto See2;


	Melee:
		TNT1 A 0;
		TNT1 A 0 {if (BossState==0) {bNOPAIN=0;}}
		HIBR L 5 Bright A_FaceTarget;
		TNT1 A 0 A_Recoil(-15);
		HIBR MN 4 Bright A_FaceTarget;
		HIBR N 0 A_FaceTarget;
		TNT1 A 0 A_Recoil(-15);
		TNT1 A 0 A_StartSound ("CyberDemonBoss/melee");
		TNT1 A 0 A_CustomMeleeAttack(random(4,6)*10, "CyberDemonBoss/melee")	;
		TNT1 A 0 A_Explode (150,200);
		HIBR O 7 Bright;
		HIBR PQ 4 Bright;
	Goto See2;

	Ram:
		TNT1 A 0;
		TNT1 A 0 A_Jumpif (CybDist(self, target) > 600, "MissileNoRam");
		TNT1 A 0 {bNOPAIN=1;}
		HIBR RS 6 Bright A_FaceTarget;
		HIBR T 0 ThrustThingZ(0,0,0,1);
		HIBR T 0 A_FaceTarget;
		TNT1 A 0 {NumShots = 5;}
		TNT1 A 0 A_StartSound ("CyberDemonBoss/charge");
	RamLoop:
		HIBR T 3 Bright A_Recoil (-20);
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossPuff",0,0,0,0,0,2);
		HIBR T 0 A_CustomMeleeAttack(80, "CyberDemonBoss/impact");
		TNT1 A 0 {NumShots --;}
		TNT1 A 0 A_JumpIfTargetInsideMeleeRange("Melee");
		TNT1 A 0 A_JumpIf(NumShots>0, "RamLoop");
		TNT1 A 0 {if (BossState==0) {bNOPAIN=0;}}
		HIBR T 10 Bright A_JumpIfTargetInsideMeleeRange("Melee");
	Goto See2;

	Death:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		HIBD QRST 8;
		TNT1 A 0 Radius_Quake (6, 25, 0, 22, 0);
		TNT1 A 0 A_StartSound("Corpse/Fall",CHAN_6);		TNT1 A 0 A_SpawnItem ("DeadCyberDemonBoss");
	Stop;

	Death.Head:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 A_StartSound("misc/xdeath4");
		TNT1 A 0 A_SpawnProjectile ("CyberDemonBossHeadExplode", 230, 0, random (0, 360), 2, random (0, 160));
		HIBF ABCD 8;
		TNT1 A 0 Radius_Quake (6, 100, 0, 22, 0);
		TNT1 A 0 A_StartSound("Corpse/Fall",CHAN_6);		TNT1 A 0 A_SpawnItem("DeadCyberDemonBoss");
	Stop;

	Death.decaptate:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 A_StartSound("misc/xdeath4");
		TNT1 A 0 A_SpawnProjectile ("XDeathHeadCyberdemonBoss", 230, 0, random (0, 360), 2, random (0, 160));
		HIBF ABCD 8;
		TNT1 A 0 Radius_Quake (6, 100, 0, 22, 0);
		TNT1 A 0 A_StartSound("Corpse/Fall",CHAN_6);		TNT1 A 0 A_SpawnItem("DeadCyberDemonBoss");
	Stop;


	XDeath:
	Death.Explosiveimpact:
	Death.Explosives: 
	Death.Landmine:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 Radius_Quake (6, 100, 0, 22, 0);
		TNT1 AAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		TNT1 AAAAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("UltraGoreSpawner", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("UltraGoreSpawner", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("BVCH_MuchMeatDeath", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 A 0 A_SpawnProjectile ("BVCH_RidiculousExplosionSpawner", 150, 0, random (0, 360), 2, 90);
		TNT1 A 0 A_SpawnProjectile ("XDeathHeadCyberDemonBoss", 220, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossGun", 180, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossArm", 180, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossTorso", 160, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossLeg1", 32, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossLeg2", 32, 0, random (0, 360), 2, random (0, 160));
	Stop;

	Death.Railgun:
	Death.Blast:
	Death.SSG:
	Death.Minigun:
	Death.Cutless:
		HIBD AB 6;
		TNT1 AAAAAAAAAAAAA 0 A_SpawnItemEx("Blood",0,0,115,0,0,0,0);
		HIBD CDED 8;
		TNT1 AAAAAAAAAAAAA 0 A_SpawnItemEx("Blood",0,0,115,0,0,0,0)	;
		HIBD CDED 8;
		TNT1 AAAAAAAAAAAAA 0 A_SpawnItemEx("Blood",0,0,115,0,0,0,0);
		HIBD CDED 8;
		TNT1 AAAAAAAAAAAAA 0 A_SpawnItemEx("Blood",0,0,115,0,0,0,0)	;
		HIBD CDEFG 8;
		HIBD H 14;
		HIBD I 6;
		TNT1 A 0 Radius_Quake (6, 100, 0, 22, 0);
		TNT1 AAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		TNT1 AAAAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		HIBD J 5 A_Scream;
		TNT1 A 0 A_SpawnProjectile ("BVCH_RidiculousExplosionSpawner", 150, 0, random (0, 360), 2, 90);
		TNT1 AAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		TNT1 AAAAAA 0 A_SpawnProjectile ("ExplosionSpawner", 180, 0, random (0, 360), 2, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("UltraGoreSpawner", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("UltraGoreSpawner", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 AAAAA 0 A_SpawnProjectile("BVCH_MuchMeatDeath", 170, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION, random (0, 180));
		TNT1 A 0 A_SpawnProjectile ("BVCH_RidiculousExplosionSpawner", 150, 0, random (0, 360), 2, 90);
		TNT1 A 0 A_SpawnProjectile ("XDeathHeadCyberDemonBoss", 220, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossGun", 180, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossArm", 180, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossTorso", 160, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossLeg1", 32, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("XDeathCyberDemonBossLeg2", 32, 0, random (0, 360), 2, random (0, 160));		
		TNT1 O 0 A_NoBlocking;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
	Stop;

	Death.Cut:
	Death.Saw:
		TNT1 A 0 A_Jump(64, "Death.Tear");
		TNT1 A 0 A_ScaleVelocity(0);
		TNT1 A 0 {bNOINTERACTION = true;}
		TNT1 A 0 A_NoBlocking;
		TNT1 AAA 0 A_SpawnProjectile ("Instestin", 170, 0, random (150, 210), 2, random (0, 40));
		TNT1 AAAA 0 A_SpawnProjectile ("brutal_FlyingBlood", 170, 0, random (170, 190), 2, random (0, 40));
		TNT1 A 0 A_SpawnProjectile ("BVCH_XDeath1", 170, 0, random (0, 360), 2, random (0, 160));
		TNT1 A 0 A_SpawnProjectile ("RipHalfCyberDemonBossUpper", 50, 0, random (0, 360), 2, random (0, 160));
		HIBE MMMM 4;
		HIBE NNNN 4;
		HIBE OOOO 4 A_SpawnItem ("Big_Blood", 170, 30);		TNT1 A 1 A_SpawnItem ("RipHalfCyberDemonBossLowerGib");
	Stop;

	Death.Ice:
	Death.IceExplosion:
	Death.Freeze:
	Death.Frost:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 A_SpawnItemEx("FrozenCyberDemonBoss", 0, 0, 0, 0, 0, 0, random(1,360), SXF_NOCHECKPOSITION);
	Stop;


	Death.Blackhole:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 A_SpawnItem("BlackHoledCyberDemonBoss");
	Stop;


	Death.Shrink:
		TNT1 A 0;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_BossDeath;
		TNT1 A 1 A_StartSound("Shrink", 3);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX22", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX21", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX20", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX19", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX18", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX17", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX16", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX15", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX14", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX13", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX12", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX11", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX10", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX09", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX08", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX07", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX06", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX05", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX04", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX03", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX02", 0, 0, 5, 0, 0);
		TNT1 A 0 A_SpawnItemEx ("CyberDemonBossShrinkFX01", 0, 0, 5, 0, 0);
		TNT1 A 1 A_SpawnItemEx ("LilCyberDemonBoss", 1);
	Stop;

	Death.Fire:
	Death.Burn:
		TNT1 A 0;
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_SpawnItem("BurningCyberDemonBoss");
	Stop;

	Death.Incinerate:
		TNT1 A 0;
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_SpawnItem("IncinerateDyingCyberDemonBoss");
	Stop;

	Death.Disintegrate:
		TNT1 A 0;
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_SpawnItem("DisintegrateDyingCyberDemonBoss");
	Stop;


	Death.Plasma:
	Death.Plasma2:
		TNT1 A 0;
		TNT1 A 0 A_BossDeath;
		TNT1 A 0 {bSHOOTABLE = false; bSOLID = false;}
		TNT1 A 0 A_SpawnItem("PlasmaDyingCyberDemonBoss");
	Stop;
	}
}





Class CyberDemonBossHolder: Actor
{
int CeilingHeight;
Default
{
  +CLIENTSIDEONLY;
  -SOLID;
  +DONTRIP;
  -COUNTKILL;
  -ALLOWTHRUFLAGS;
  +STOPRAILS;
  +FLOORCLIP;
  +FLOORHUGGER;
  +THRUACTORS;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
  +BOSS;
  -BOSSDEATH;
  Scale 0.05;
  Speed 0;
  Height 5;
  Radius 25;
  Health 1;
  Renderstyle "Add";
  Gravity 5;
  Mass 1000;
}
  States
	{
	Spawn:
		TNT1 A 0 A_ScaleVelocity(0);
	SpawnLoop:
		TNT1 A 1 A_CheckFloor("Rescaling");
		TNT1 A 0
		{
		if(waterlevel >= 1) {SetState(FindState("Rescaling"));}
		}
	Loop;

	Rescaling:
		TNT1 A 0;
		TNT1 A 0
		{
			Vector2 ofs = RotateVector((0, 0), 0); 
			Vector3 ppos = Vec3Offset(ofs.x, ofs.y, 0);
			let mo = Spawn("CyberDemonBossHolderStone", ppos);
			if (mo)
				{mo.master = self;}
		}
		TNT1 A 0
		{
		//radius = 20;
		bTHRUACTORS = false;
		bSOLID = true;
		}
		TNT1 A 0;
		TNT1 A 0 {Height = BVCH_CyberBossCompat.RoomHeight(self);}
		//TNT1 A 0 {Console.Printf("New Real Height: %f", self.Height);}

	Idle:
		TNT1 A 5 {if (!master || master.health <= 0) {SetState(FindState("death"));}}
	Loop;

	Death:
	Death.Inv:
		TNT1 A 0;
		TNT1 A 0 A_KillChildren ("Inv", KILS_FOILINVUL, "CyberDemonBossHolderStone");
	Stop;
	}
}


Class CyberDemonBossHolderStone: Actor
{
const sm = 0.25;
double sx;
double sy;
int t;
Default
{
  Radius 1;
  Height 1;
  Scale 0.25;
  +CLIENTSIDEONLY;
  -SOLID;
  +NOCLIP;
  +THRUACTORS;
  +NOGRAVITY;
  +DONTFALL;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
  Renderstyle "Normal";
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_ScaleVelocity(0);

		TNT1 A 0 A_Jump(256, "Spawn1", "Spawn2", "Spawn3");
	
	Spawn1:
		HIBX A 1 Bright A_Jump(256, "Rescaling");
	Spawn2:
		HIBX B 1 Bright A_Jump(256, "Rescaling");
	Spawn3:
		HIBX C 1 Bright A_Jump(256, "Rescaling");


	Rescaling:
	"####" "#" 0 {
	sx = frandom(0.7,1.2);
	sy = frandom(0.7,1.2)/3;
	bSPRITEFLIP=random(0,1);}
	//"####" "#" 0 {Console.Printf("sx: %f", sx);}
	//"####" "#" 0 {Console.Printf("sy: %f", sy);}

		"####" "###" 1 Bright
		{
		A_SetScale(sx, Scale.Y+sy);
		A_FadeIn(0.2);
		}
		
	Idle:
		"####" "#" 5 Bright;
	Loop;

	Death:
	Death.Inv:
		"####" "#" 0;
		"####" "###" 1 Bright
		{
		A_SetScale(sx, Scale.Y-sy);
		A_FadeOut(0.2);
		}
	Stop;
	}
}

Class CyberDemonBossWaveArmSpark: Actor
{
Default
{
  Radius 1;
  Height 1;
  +NOGRAVITY;
  +THRUACTORS;
  -SOLID;
  +NOINTERACTION;
  Scale 0.7;
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossArmLightnings",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION);
		NLIT BCDEFG 1 Bright;
	Stop;
	}
}

Class CyberDemonBossArmLightnings: Actor
{
Default
{
  renderstyle "Add";
  Damage 0;
  Alpha 0.95;
  scale 1.0;
  +NOGRAVITY;
  +THRUACTORS;
}
	States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_Jump (256, "Spawn1", "Spawn2", "Spawn3", "Spawn4", "Spawn5", "Spawn6", "Spawn7", "Spawn8", "Spawn9", "Spawn10");
		HLI1 ACEGIK 1 bright;
	Stop;
	Spawn1:
		TNT1 A 0;
		HLI2 ACEGIK 1 bright;
	Stop;
	Spawn2:
		TNT1 A 0;
		HLI3 ACEGIK 1 bright;
	Stop;
	Spawn3:
		TNT1 A 0;
		HLI3 ACEGIK 1 bright;
	Stop;
	Spawn4:
		TNT1 A 0;
		HLI4 ACEGIK 1 bright;
	Stop;
	Spawn5:
		TNT1 A 0;
		HLI5 ACEGIK 1 bright;
	Stop;
	Spawn6:
		TNT1 A 0;
		HLI2 LNPRTV 1 bright;
	Stop;
	Spawn7:
		TNT1 A 0;
		HLI3 LNPRTV 1 bright;
	Stop;
	Spawn8:
		TNT1 A 0;
		HLI3 LNPRTV 1 bright;
	Stop;
	Spawn9:
		TNT1 A 0;
		HLI4 LNPRTV 1 bright;
	Stop;
	Spawn10:
		TNT1 A 0;
		HLI5 LNPRTV 1 bright;
	Stop;
	}
}

Class CyberDemonBossWave : FastProjectile
{
Default
{
  DamageType "Fire";
  Radius 32;
  Height 4;
  Speed 50;
  Damage 35;
  PROJECTILE;
  +THRUGHOST;
  +ROLLSPRITE;
  RenderStyle "Add";
  Alpha 1;
  DeathSound "weapons/StachanovHit";
  Decal "BigScorch";
  Scale 2;
  MissileType "CyberDemonBossWavetrail";
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_StartSound("Weapons/StachanovFly",6,1.0,1);
	Fly:
		TNT1 A 6;
	Loop;
	Death:
		TNT1 A 0 A_StopSound(6);
		TNT1 A 0 A_StartSound("Weapons/YamatoExp",3);
		TNT1 A 0 A_Explode(random(10,13),8,0,0);
		TNT1 AAAA 0 A_SpawnItemEx("CyberDemonBossWaveSpark", random(19,-19), random(19,-19), random(19,-19), 0, 0, 0, 0, 128, 0);
		TNT1 A 0 {A_SetScale (0.25); A_SetRoll(random(0,360));}
		YA36 CCCCC 1 Bright
		{
		A_SetScale((Scale.X+0.1)*1.2, Scale.Y+0.1);
		A_SetRoll(roll+15);
		A_FadeOut(0.2);
		}		
	Stop;
	}
}

Class CyberDemonBossWavetrail: Actor
{
Default
{
  RenderStyle "Add";
  Scale 0.04;
  Alpha 1;
 -SOLID
 +NOINTERACTION;
 +NOGRAVITY;
 +CLIENTSIDEONLY;
}
  States
  {
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_SetScale(Scale.X+0.32, Scale.Y+0.02);
		YA36 C 1 Bright;

	Trolololo:
		TNT1 A 0 A_SetScale(Scale.X -0.08, Scale.Y-0.01);
		YA36 C 1 Bright A_FadeOut(0.2);
	Loop;
  }
}


Class CyberDemonBossWaveSpark: Actor
{
Default
{
  RenderStyle "Translucent";
  //Scale 0.0125;
  //Scale 0.75;
  Scale 0.025;
  +NOINTERACTION;
  +NOGRAVITY;
  +ROLLSPRITE
  //+CLIENTSIDEONLY;
}
	States
	{
	Spawn:
		TNT1 A 0 NoDelay A_JumpIf(Scale.X <= 0, "NULL");
		TNT1 A 0 A_SetScale(Scale.X-0.00075);
		YA36 C 3 bright A_ChangeVelocity (frandom(-0.8, 0.8), frandom(-0.8, 0.8), frandom(-0.8, 0.8), 0);
		YA36 C 1 bright A_FadeOut(0.05);
	Loop;
	}
}


Class CyberDemonBossocketRainUpwards: Actor
{
int flytime;
Default
{
  Projectile;
  Speed 0;
  Radius 3;
  Height 2;
  +THRUACTORS;
  +SKYEXPLODE;
  Scale 0.6;
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_StartSound("TYSMFI",CHAN_AUTO, CHANF_OVERLAP);
		TNT1 A 0 A_StartSound("weapons/rocketloop",CHAN_BODY,CHANF_LOOP);
	SpawnLoop:
		MIC8 B 1 Bright;
		TNT1 A 0
			{
			//A_SpawnItemEx("RocketTrailFire",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION);
			//A_SpawnItemEx("RocketTrailSmoke",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION);
			A_SpawnItemEx("RocketTrailSparks",-10,0,0,-5,0,0);
			}
		TNT1 A 0 {flytime++;}
		TNT1 A 0 A_JumpIf (flytime<50, "SpawnLoop");
	Goto Death;

	Death:
		TNT1 A 0;
/*
		TNT1 A 0
			{
			if (master && master.target && master.target.health>0)
				{
				master.A_VileTarget("CyberDemonBossGroundTarget");
				}
			}
*/
	Stop;
	}
}


Class CyberDemonBossGroundTargetSpawner: Actor
{
Default
{
  Radius 1;
  Height 1;
  Scale 0.025;
  Alpha 0.8;
  Renderstyle "Add";
  +CLIENTSIDEONLY;
  -SOLID;
  +NOCLIP;
  +THRUACTORS;
  +NOGRAVITY;
  +DONTFALL;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +NORADIUSDMG;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossGroundTarget", random(-250,250), random(-250,250), 0, 0, 0, 0, 0, SXF_NOCHECKPOSITION);
	Stop;
	}
}


Class CyberDemonBossGroundTargetSpawner2: Actor
{
Default
{
  Radius 1;
  Height 1;
  Scale 0.025;
  Alpha 0.8;
  Renderstyle "Add";
  +CLIENTSIDEONLY;
  -SOLID;
  +NOCLIP;
  +THRUACTORS;
  +NOGRAVITY;
  +DONTFALL;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +NORADIUSDMG;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossGroundTarget", random(-300,300), random(-300,300), 0, 0, 0, 0, 0, SXF_NOCHECKPOSITION);
	Stop;
	}
}

Class CyberDemonBossGroundTarget : Actor
{
  int NumIteration;
Default
{
  Radius 1;
  Height 1;
  Scale 0;
  Alpha 0;
  Renderstyle "Add";
  Mass 50;
  +CLIENTSIDEONLY;
  -SOLID;
  +NOCLIP;
  +THRUACTORS;
  -NOGRAVITY;
  -DONTFALL;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +NORADIUSDMG;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
  +FLATSPRITE;
  +FLOORHUGGER;
  +FLOORCLIP;
 }
	States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_ScaleVelocity(0);
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossGroundTargetRay", 0, 0, 0, 0, 0, 0, 0, SXF_SETMASTER|SXF_NOCHECKPOSITION);
	SpawnLoop:
		TNT1 A 2 A_CheckFloor("SpawnContinue");
	Loop;
	SpawnContinue:
		VINR AAAAA 1 Bright {
			A_SetScale((Scale.Y+0.6), Scale.Y+0.6);
			A_FadeIn(0.2);
			}
		VINR A random(35, 70) Bright;
		TNT1 A 0 A_SpawnItemEx("CyberDemonBossocketRainDown", 0, 0, (BVCH_CyberBossCompat.RoomHeight(self)-10), 0, 0, 0, 0, SXF_SETMASTER|SXF_NOCHECKPOSITION);

	Death:
	Death.KillEffects:
		TNT1 A 0;
		TNT1 A 0 A_KillChildren ("KillEffects", KILS_FOILINVUL, "CyberDemonBossGroundTargetRay");
		VINR AAAAA 1 {
			A_SetScale((Scale.Y-0.6), Scale.Y-0.6);
			A_FadeOut(0.2);
			}
	Stop;
	}
}


Class CyberDemonBossGroundTargetRay: Actor
{
Default
{
  Radius 1;
  Height 1;
  Scale 0.025;
  Alpha 0;
  Renderstyle "Add";
  +CLIENTSIDEONLY;
  -SOLID;
  +NOCLIP;
  +THRUACTORS;
  +NOGRAVITY;
  +DONTFALL;
  +NOTELEPORT;
  -PUSHABLE;
  +NODAMAGETHRUST;
  +NOTARGET;
  +NORADIUSDMG;
  +INVULNERABLE;
  +NOBLOOD;
  +NOBLOODDECALS;
  +SHOOTABLE;
  +NOICEDEATH;
  +DONTTHRUST;
}
  States
	{
	Spawn:
		TNT1 A 0 {Height = BVCH_CyberBossCompat.RoomHeight(self);}
		TNT1 A 0 {Scale.Y = BVCH_CyberBossCompat.RoomHeight(self);}

	SpawnContinue:
		YAE3 JJJJJ 1 Bright {
			A_FadeIn(0.2);
			}
	SpawnLoop:
		YAE3 J 6 Bright;
	Loop;

	Death.KillEffects:
		YAE3 JJJJJ 1 Bright {
			A_FadeOut(0.2);
			}
	Stop;
	}
}


Class CyberDemonBossocketRainDown: Actor
{
Default
{
  Projectile;
  Speed 0;
  Radius 3;
  Height 5;
  +SPAWNCEILING;
  +CEILINGHUGGER;
  -NOGRAVITY;
  Gravity 2.5;
  Scale 0.6;
  DeathSound "CyberDemonBoss/rocklx";
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_StartSound("weapons/rocketloop",CHAN_BODY,CHANF_LOOP);
	SpawnLoop:
		MIC8 C 1 Bright
			{
			//A_SpawnItemEx("RocketTrailFire",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION);
			//A_SpawnItemEx("RocketTrailSmoke",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION);
			A_SpawnItemEx("RocketTrailSparks",-10,0,0,-5,0,0);
			}
	Loop;

	Death:
		TNT1 A 0;
		TNT1 A 0 A_Explode((80), 50);
		TNT1 A 0
		{
			A_StopSound(CHAN_BODY);
			//A_StartSound("FAREXPL", CHAN_AUTO,CHANF_OVERLAP,0.5,0,1.1);
			Radius_Quake (2, 4, 0, 7, 0);
			A_SpawnItemEx ("BVCH_DetectFloorCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			A_SpawnItemEx ("BVCH_DetectCeilCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			A_SpawnItemEx ("BVCH_ExplosionFlareSpawner",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			A_SpawnItemEx ("LiquidExplosionEffectSpawner",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
			A_SpawnProjectile ("ExplosionSmokeFast22", 0, 0, random (0, 360), 2, random (0, 360));
			A_SpawnProjectile ("MediumExplosionFlames", 0, 0, random (0, 360), 2, random (0, 360));
			A_SpawnProjectile ("PBExplosionparticles", 0, 0, random (0, 360), 2, random (40, 90));
			A_SpawnProjectile ("PBExplosionparticles2", 0, 0, random (0, 360), 2, random (40, 90));
			A_SpawnProjectile ("PBExplosionparticles3", 10, 0, random (0, 360), 2, random (40, 90));
		}
		TNT1 A 0 A_Jump(256, "Spawn1", "Spawn2", "Spawn3");
	Spawn1:
		X004 ABCDE 1 bright Light("EXPLOSIONFLASH");
		X004 FGHIJKLMNOPQ 1 bright;
	Stop;
	Spawn2:
		X003 ABCDE 1 bright Light("EXPLOSIONFLASH");
		X003 FGHIJKLMNOPQRSTUVWXYZ 1 bright;
	Stop;
	Spawn3:
		X125 ABCDE 1 bright Light("EXPLOSIONFLASH");
		X125 FGHIJKLMNOPQR 1 bright;
	Stop;
	}
}




Class CyberDemonBossPuff: Actor
{
Default
{
  +NOBLOCKMAP;
  +NOGRAVITY;
  +PUFFONACTORS;
  RenderStyle "Translucent";
  Alpha 0.6;
  Speed 1;
  Scale 2;
}
  States
	{
	Spawn:
		FHFX STUVW 4;
	Stop;
	}
}



Class CyberDemonBossLightningStrike: Actor
{
const sy = 256;
int Tick;
Default

{
  Scale 1.0;
  RenderStyle "Add";
  Alpha 0.85;
  Radius 16;
  Height 14;
  Speed 0;
  Damage 1;
  PROJECTILE;
  +MISSILE;
  +RIPPER;
  RipperLevel 2;
  +FLOORCLIP;
  +FLOORHUGGER;
  +CEILINGHUGGER
  +NOGRAVITY;
  +NOINTERACTION;
}
  States
	{
	Spawn:
		TNT1 AAAAAA 0 A_SpawnProjectile("CyberDemonBossHellStormCloudEffect", random(-65, 65), random(-65, 65));
		TNT1 A 2;
		TNT1 A 0 {bSPRITEFLIP = random(0,1);}
		TNT1 A 0 {
				Height = BVCH_CyberBossCompat.RoomHeight(self);
				Scale.Y = Scale.Y*(height/sy);
				}
		HIBX DEF 1 Bright;
		TNT1 A 0 A_SpawnItemEx("ObeliskExplode",1,1,15,0,0,0,0);

		TNT1 A 0;
		TNT1 A 0 A_StartSound("weapons/devzap",2,1.0,0,0.6);
		HIBX GHIGHI 1 Bright
			{
			if (tick > 2)
				{
				bNOINTERACTION = False;
				tick = 0;
				}
			else
				{
				bNOINTERACTION = True;
				tick++;
				}
			}
		TNT1 A 0 A_StartSound("weapons/devzap",2,1.0,0,0.6);
		HIBX JKL 1 Bright
			{
			if (tick > 1)
				{
				bNOINTERACTION = False;
				tick = 0;
				}
			else
				{
				bNOINTERACTION = True;
				tick++;
				}
			}
		TNT2 AAAAA 4 A_SpawnProjectile ("BVCH_PlasmaSmoke", 1, 0, random (0, 360), 2, random (0, 160));
	Stop;
	 }
}



Class CyberDemonBossHellStormCloudEffect: Actor
{
Default
{
	Projectile;
	+MISSILE;
	+NoGravity;
	-SHOOTABLE;
	+NOBLOOD;
	//+RIPPER;
	+THRUGHOST;
	+FloorClip;
	+CeilingHugger;
	+SpawnCeiling;
	+BLOODLESSIMPACT;
	+NODAMAGETHRUST;
	+THRUACTORS;
	Damage 0;
	RenderStyle "add";
	DamageType "Disintegrate";
	Species "Cyberdemon";
	Speed 0;
	Scale 0.25;
	Alpha 0.5;
	Translation "0:255=%[0,0,0] : [0.89,0.69,0.48]";
	//Seesound "redburn";
}
	States
	{
	Spawn:
		GTXL KLMNOPQRST 1 BRIGHT A_SetScale(Scale.X+0.05, Scale.Y+0.05);
		GTXL TSRQPONMLK 1 BRIGHT A_SetScale(Scale.X+0.05, Scale.Y+0.05);
		GTXL KLMNOPQRST 1 BRIGHT A_SetScale(Scale.X+0.05, Scale.Y+0.05);
		GTXL TSRQPONMLK 1 BRIGHT A_SetScale(Scale.X+0.05, Scale.Y+0.05);
		GTXL KLMNOPQRST 1  A_FadeOut( 0.05);
	Stop;
	}
}


Class CyberDemonBossLaserChargeEffect: Actor
{
Default
{
  Renderstyle "Add";
  +NOINTERACTION;
  +FORCEXYBILLBOARD;
  +ROLLSPRITE;
  //Translation "0:255=%[0,0,0]:[1.0,1.0,0.0]";
  Scale 1.5;
  Alpha 0.25;
  ReactionTime 10;
}
  States
	{
	Spawn:
		TNT1 A 0;
		TNT1 A 0 A_SetRoll(random(0, 359));
		SPRK A 1 Bright A_SetScale(Scale.X-0.15);
		SPRK A 0 A_Countdown;
	Loop;
	Death:
		TNT1 A 1;
	Stop;
	}
}

Class CyberDemonBossLaserChargeSpark: Actor
{
Default
{
  RenderStyle "Add";
  //Scale 0.0125;
  //Scale 0.75;
  Scale 0.5;
  Alpha 0.8;
  +NOINTERACTION;
  +NOGRAVITY;
  //+CLIENTSIDEONLY;
}
	States
	{
	Spawn:
		TNT1 A 0 NoDelay A_JumpIf(Scale.X <= 0, "NULL");
		TNT1 A 0 A_SetScale(Scale.X-0.00075);
		SPRK S 3 bright A_ChangeVelocity (frandom(-0.8, 0.8), frandom(-0.8, 0.8), frandom(-0.8, 0.8), 0);
		SPRK S 1 bright A_FadeOut(0.05);
	Loop;
	}
}

class CyberDemonBossedAimDot : Actor
{
Default
{
  Radius 1;
  Height 1;
  Renderstyle "Add";
  Alpha 0.3;
  Scale 0.5;
  +NOINTERACTION;
  +NOGRAVITY;
  -SOLID;
  +THRUACTORS;
  +DONTSPLASH;
  //+CLIENTSIDEONLY;
}
	States
	{
	Spawn:
		TTRR A 3 Bright; 
	Stop;
	}
}



Class CyberDemonBossLaserFXSmall: Actor
{
  Default
  {
  +NOINTERACTION;
  +NOGRAVITY;
  -SOLID;
  +THRUACTORS;
  +DONTSPLASH;
  RenderStyle "Add";
  Alpha 0.9;
  Scale 0.3;
  //Translation "0:255=%[0,0,0] : [0.89,0.4,0.0]";
}
	states
	{
	Spawn:
		SPRK AAAAAAAAAAAA 1 bright A_FadeOut(0.08);
	stop;
  }
}

Class CyberDemonBossLaserFXBig: Actor
{
  Default
  {
  +NOINTERACTION;
  +NOGRAVITY;
  -SOLID;
  +THRUACTORS;
  +DONTSPLASH;
  RenderStyle "Add";
  Alpha 0.9;
  Scale 0.5;
  //Translation "0:255=%[0,0,0] : [0.89,0.4,0.0]";
}
	states
	{
	Spawn:
		SPRK AAAAAAAAAAAA 1 bright A_FadeOut(0.08);
	stop;
  }
}

//Very important! Decal spawner.
class CyberDemonBossLaserDecalProjectile: Actor
{
	// Custom internal variable to hold the passed decal name dynamically
	string targetDecal;

	Default
	{
  PROJECTILE;
  Radius 4;
  Height 4;
  Speed 100;
  Damage 0;
  +NOBLOCKMAP;
  +NOGRAVITY;
  +THRUACTORS;
  +DONTSPLASH;
  +NOTELEPORT;
	}

	States
	{
	Spawn:
		TNT1 A 1;
		Loop;
	Death:
	XDeath:
	Crash:
		// Projectile successfully collided with the map geometry
		TNT1 A 0 
		{
			// If a valid decal name was passed, spray it directly from the collision point
			if (targetDecal != "" && targetDecal != "None")
			{
				A_SprayDecal(targetDecal, 16.0);
			}
		}
		Stop;
	}
}

Class CyberDemonBossLaserExplosionSmall: Actor
{
Default
{
  Radius 0;
  Height 0;
  +NOGRAVITY;
  +NOINTERACTION;
  +NOBLOCKMAP;
  -SOLID;
  +NOTELEPORT;
  +ForceXYBillboard;
  //+CLIENTSIDEONLY;
}
	States
	{
	Spawn:
		TNT1 A 0 Radius_Quake (2, 16, 0, 15, 0);//(intensity, duration, damrad, tremrad, tid)
		TNT1 A 0 A_SpawnItem("SuperExpensiveParticleSpawner");
		TNT1 A 0 A_SpawnItemEx ("BVCH_DetectFloorCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
		TNT1 A 0 A_SpawnItemEx ("BVCH_DetectCeilCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
		TNT1 A 0 A_SpawnItemEx ("BVCH_ExplosionFlareSpawner",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
		TNT1 A 0 A_SpawnItemEx ("CyberDRocketExplosion",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
		TNT1 A 0 A_SpawnItemEx ("NewRocketExploFX", 0, 0, 0);
		TNT1 AA 0 A_SpawnProjectile ("BVCH_ExplosionParticleHeavy", 0, 0, random (0, 360), 2, random (0, 180));
		TNT1 AA 0 A_SpawnProjectile ("BVCH_ExplosionParticleHeavy", 0, 0, random (0, 360), 2, random (0, 360));
		TNT1 AA 0 A_SpawnProjectile ("ExplosionParticleVeryFast", 0, 0, random (0, 360), 2, random (0, 360));
		TNT1 AA 0 A_SpawnProjectile ("MediumExplosionFlames", 0, 0, random (0, 360), 2, random (0, 360));
		EXPL AA 0 A_SpawnProjectile ("ExplosionSmokeFast22", 0, 0, random (0, 360), 2, random (0, 360));
		TNT1 A 1;
		TNT1 A 0 A_StartSound("FAREXPL", 3);
	Stop;
	}
}


Class CyberDemonBossLaserExplosionBig: Actor
{
Default
{
  Radius 0;
  Height 0;
  +NOGRAVITY;
  +NOINTERACTION;
  +NOBLOCKMAP;
  -SOLID;
  +NOTELEPORT;
  +ForceXYBillboard;
  //+CLIENTSIDEONLY;
}
	States
	{
	Spawn:
		TNT1 A 0 Radius_Quake (2, 16, 0, 15, 0);//(intensity, duration, damrad, tremrad, tid)
		TNT1 A 0  {
				A_SpawnItemEx ("ZombieRocketExplosion",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
				A_StopSound(CHAN_BODY);
				A_StartSound("Explosion", CHAN_AUTO,CHANF_OVERLAP);
				A_StartSound("FAREXPL", CHAN_AUTO|CHANF_OVERLAP);
				Radius_Quake (3, 8, 0, 15, 0);
				A_SpawnItemEx ("BVCH_DetectFloorCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
				A_SpawnItemEx ("BVCH_DetectCeilCrater",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
				A_SpawnItemEx ("BVCH_ExplosionFlareSpawner",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
				A_SpawnItemEx("NewRocketExploFX", 0, 0, 0);
				A_SpawnItemEx ("LiquidExplosionEffectSpawner",0,0,0,0,0,0,0,SXF_NOCHECKPOSITION,0);
				A_SpawnProjectile("ExplosionSmokeFast22", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("ExplosionSmokeFast22", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("ExplosionSmokeFast22", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("MediumExplosionFlames", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("MediumExplosionFlames", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("MediumExplosionFlames", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (0, 360));
				A_SpawnProjectile("PBExplosionparticles", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (40, 90));
				A_SpawnProjectile("PBExplosionparticles", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (40, 90));
				A_SpawnProjectile("PBExplosionparticles2", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (40, 90));
				A_SpawnProjectile("PBExplosionparticles2", 0, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (40, 90));
				A_SpawnProjectile("PBExplosionparticles3", 10, 0, random (0, 360), CMF_BADPITCH | CMF_ABSOLUTEPITCH | CMF_AIMDIRECTION | SXF_NOCHECKPOSITION, random (40, 90));
		}
	Stop;
	}
}