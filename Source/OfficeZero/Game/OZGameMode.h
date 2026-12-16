#pragma once
#include "CoreMinimal.h"
#include "GameFramework/GameModeBase.h"
#include "OZGameMode.generated.h"
UCLASS()
class OFFICEZERO_API AOZGameMode : public AGameModeBase
{
    GENERATED_BODY()
public:
    AOZGameMode();
    virtual void BeginPlay() override;
};
