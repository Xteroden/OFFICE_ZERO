#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Actor.h"
#include "OZOfficeBlockout.generated.h"
UCLASS()
class OFFICEZERO_API AOZOfficeBlockout : public AActor
{
    GENERATED_BODY()
public:
    AOZOfficeBlockout();
    virtual void OnConstruction(const FTransform& Transform) override;
private:
    UPROPERTY()
    TObjectPtr<USceneComponent> SceneRoot;
    void AddCube(const FVector& Location, const FVector& Scale);
};
