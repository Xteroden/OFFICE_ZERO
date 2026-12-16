#include "OZOfficeBlockout.h"
#include "Components/SceneComponent.h"
#include "Components/StaticMeshComponent.h"
#include "Engine/StaticMesh.h"
#include "UObject/ConstructorHelpers.h"
AOZOfficeBlockout::AOZOfficeBlockout()
{
    PrimaryActorTick.bCanEverTick = false;
    SceneRoot = CreateDefaultSubobject<USceneComponent>(TEXT("SceneRoot"));
    SetRootComponent(SceneRoot);
}
void AOZOfficeBlockout::OnConstruction(const FTransform& Transform)
{
    Super::OnConstruction(Transform);
    TArray<USceneComponent*> Children;
    SceneRoot->GetChildrenComponents(false, Children);
    for (USceneComponent* Child : Children) if (Child) Child->DestroyComponent();
    AddCube(FVector(0, 0, -20), FVector(30, 8, 0.2f));
    AddCube(FVector(0, 410, 150), FVector(30, 0.2f, 3));
    AddCube(FVector(0, -410, 150), FVector(30, 0.2f, 3));
    AddCube(FVector(1490, 0, 150), FVector(0.2f, 8, 3));
    AddCube(FVector(-1490, 0, 150), FVector(0.2f, 8, 3));
    AddCube(FVector(-650, 250, 140), FVector(0.2f, 3.0f, 2.8f));
    AddCube(FVector(-1050, 250, 140), FVector(0.2f, 3.0f, 2.8f));
    AddCube(FVector(650, -250, 140), FVector(0.2f, 3.0f, 2.8f));
    AddCube(FVector(1050, -250, 140), FVector(0.2f, 3.0f, 2.8f));
    AddCube(FVector(-500, 80, 45), FVector(2.2f, 0.65f, 0.45f));
    AddCube(FVector(500, -80, 45), FVector(2.2f, 0.65f, 0.45f));
    AddCube(FVector(-1050, 300, 40), FVector(1.0f, 0.55f, 0.4f));
    AddCube(FVector(1050, -300, 40), FVector(1.0f, 0.55f, 0.4f));
}
void AOZOfficeBlockout::AddCube(const FVector& Location, const FVector& Scale)
{
    static ConstructorHelpers::FObjectFinder<UStaticMesh> CubeFinder(TEXT("/Engine/BasicShapes/Cube.Cube"));
    if (!CubeFinder.Succeeded()) return;
    UStaticMeshComponent* Mesh = NewObject<UStaticMeshComponent>(this);
    Mesh->SetStaticMesh(CubeFinder.Object);
    Mesh->SetMobility(EComponentMobility::Static);
    Mesh->SetupAttachment(SceneRoot);
    Mesh->SetRelativeLocation(Location);
    Mesh->SetRelativeScale3D(Scale);
    Mesh->RegisterComponent();
}
