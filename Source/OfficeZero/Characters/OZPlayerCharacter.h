#pragma once
#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "OZPlayerCharacter.generated.h"
class UCameraComponent;
class USpringArmComponent;
UCLASS()
class OFFICEZERO_API AOZPlayerCharacter : public ACharacter
{
    GENERATED_BODY()
public:
    AOZPlayerCharacter();
protected:
    virtual void BeginPlay() override;
    virtual void SetupPlayerInputComponent(UInputComponent* PlayerInputComponent) override;
    void MoveForward(float Value);
    void MoveRight(float Value);
    void TurnCamera(float Value);
    void LookCamera(float Value);
    void StartSprint();
    void StopSprint();
    void ToggleCrouch();
    void StartAim();
    void StopAim();
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera")
    TObjectPtr<USpringArmComponent> CameraBoom;
    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category="Camera")
    TObjectPtr<UCameraComponent> FollowCamera;
    UPROPERTY(EditAnywhere, Category="Movement")
    float WalkSpeed = 250.0f;
    UPROPERTY(EditAnywhere, Category="Movement")
    float SprintSpeed = 430.0f;
    UPROPERTY(EditAnywhere, Category="Camera")
    float CameraSensitivity = 1.0f;
};
