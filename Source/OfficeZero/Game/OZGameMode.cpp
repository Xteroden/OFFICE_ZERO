#include "OZGameMode.h"
#include "Characters/OZPlayerCharacter.h"
#include "World/OZOfficeBlockout.h"
#include "Engine/World.h"
AOZGameMode::AOZGameMode()
{
    DefaultPawnClass = AOZPlayerCharacter::StaticClass();
}
void AOZGameMode::BeginPlay()
{
    Super::BeginPlay();
    if (UWorld* World = GetWorld())
    {
        World->SpawnActor<AOZOfficeBlockout>(AOZOfficeBlockout::StaticClass(), FVector::ZeroVector, FRotator::ZeroRotator);
    }
}
