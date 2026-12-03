#include <iostream>
#include <iomanip>
#include <math.h>
#include <string>

// Khai báo các biến
int dinoCount = 0;
int dangerLevel = 0;
double temperature = 0;
char terrainType;
double distance = 0;
int vehicleEnergy = 0;
int roadBlocked = 0;
int lavaNearby = 0;
int rexAvailable = 0;
int marshallReady = 0;
int rescueEquipment = 0;
int specialRescueReady = 0;

double emergencyScore = 0;
double rescuePower = 0; 

// Phân cảnh 1
std::string getEmergencyScore(int dinoCount, int dangerLevel, double temperature, double distance, double &emergencyScore)
{
    emergencyScore = dinoCount * 3 + dangerLevel * 5 + temperature * 0.2 + distance * 2;

    if (emergencyScore >= 80) 
        return "CRITICAL";
    else if ((60 <= emergencyScore) && (emergencyScore < 80)) 
        return "HIGH";
    else if ((40 <= emergencyScore) && (emergencyScore < 60))
        return "MEDIUM";
    else 
        return "LOW";
}

// Phân cảnh 2
std::string chooseRescuer(char terrainType, int lavaNearby, int marshallReady, int dinoCount, int rexAvailable) {
    std::string mainMember = "";
    std::string supporter1 = "";
    std::string supporter2 = "";

    // Chọn Main
    switch (terrainType)
    {
    case 'F':
        mainMember = "Chase";
        break; 

    case 'M':
        mainMember = "Rubble";
        break;

    case 'W':
        mainMember = "Zuma";
        break;
    
    case 'V':
        if (marshallReady == 1)    
            mainMember = "Marshall";
        else
            mainMember = "Skye"; 
        break; 

        default:
            break; 
    }

// Chọn Pup
    if(mainMember != "Marshall" && lavaNearby == 1 && marshallReady == 1)
        supporter1 = "Marshall";
    if (mainMember != "Rex" && dinoCount >= 10 && rexAvailable == 1)
        supporter2 = "Rex";

// Chuẩn bị để return
    std::string mainPup;
    if (mainMember != "" && supporter1 != "" && supporter2 != "")
        mainPup = mainMember + '\n' + "Support: Marshall" + '\n' + 
                  "Support: Rex";
    else if (supporter1 == "" && supporter2 != "")
        mainPup = mainMember + '\n' + "Support: Rex";
    else if (supporter2 == "" && supporter1 != "")
        mainPup = mainMember + '\n' + "Support: Marshall";
    else
        mainPup = mainMember; 

    return mainPup; 
    }

// Phân cảnh 3

std::string evaluateRescuePower(int vehicleEnergy, int rescueEquipment, int rexAvailable, int dinoCount, int marshallReady, 
int lavaNearby, int roadBlocked, char terrainType, double &rescuePower) {
    rescuePower = vehicleEnergy * 0.4 + rescueEquipment * 0.4;

    if (rexAvailable == 1 && dinoCount >= 10) 
        rescuePower += 10;
    if (marshallReady == 1 && lavaNearby == 1)
        rescuePower += 10;
    if (roadBlocked == 1)
        rescuePower -= 15;
    if (terrainType == 'M')
        rescuePower -= 5;
    if (terrainType == 'V')
        rescuePower -= 10;

// Đánh giá rescuePower
    if (rescuePower >= 70)
        return "STRONG";
    else if (rescuePower >= 50 && rescuePower < 70) 
        return "READY";
    else if (rescuePower >= 30 && rescuePower < 50)
        return "RISKY";
    else
        return "NOT READY";
}

// Phân cảnh 4
std::string status(double emergencyScore, double rescuePower, int specialRescueReady)
{
    if (emergencyScore >= 80 && rescuePower < 30)
        return "MISSION FAILED - AREA TOO DANGEROUS";
    else if (rescuePower >= 70 && emergencyScore < 80) {
        return "PERFECT RESCUE"; } 
    else if (rescuePower >= 50)
        return "RESCUE SUCCESS";
    else if (30 <= rescuePower && rescuePower < 50 && specialRescueReady == 1)
        return "SPECIAL RESCUE PLAN ACTIVATED";
    else
        return "RETREAT AND REGROUP"; 
}

int main()
{

    std::cin >> dinoCount >> dangerLevel >> temperature >> terrainType >> distance >> vehicleEnergy >> roadBlocked 
    >> lavaNearby >> rexAvailable >> marshallReady >> rescueEquipment >> specialRescueReady;

    std::string evaluateResult = evaluateRescuePower(vehicleEnergy, 
    rescueEquipment, rexAvailable, dinoCount, marshallReady, lavaNearby, roadBlocked, terrainType, rescuePower); 

    std::string emergencyLevel = getEmergencyScore(dinoCount, dangerLevel, temperature, distance, emergencyScore);

    std::cout << "[Scene 1] Emergency: " << emergencyLevel << " "
              << "(score = " << std::fixed << std::setprecision(1) << emergencyScore << ")" << '\n';

    std::cout << "[Scene 2] Main Pup: " << chooseRescuer(terrainType, lavaNearby, marshallReady, dinoCount, rexAvailable) << '\n';

    std::cout << "[Scene 3] Rescue Power: " << std::fixed << std::setprecision(1) << rescuePower << " - " << evaluateResult << '\n';

    std::cout << "[Scene 4] Result: " << status(emergencyScore, rescuePower, specialRescueReady); 
}
