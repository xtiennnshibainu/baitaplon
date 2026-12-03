#include <iostream>
#include <iomanip>
#include <cmath>
#include <string>
using namespace std;

double calculateAverageSpeed(int speed[], int size)
{
    double total = 0;
    for (int i = 0; i < size; i++)
        total += speed[i];
    return total / size;
}

int findMaxSpeed(int speed[], int size)
{
    int maxSpeed = speed[0];
    for (int i = 1; i < size; i++)
        if (speed[i] > maxSpeed)
            maxSpeed = speed[i];
    return maxSpeed;
}

double calculateSuspicion(int suspectSpeed, double blackRiderSpeed,
                          int cameraMatch, int vehicleMatch,
                          int evidence, int alibi)
{
    double suspicion = 0;
    double speedDiff = fabs(suspectSpeed - blackRiderSpeed);

    if (speedDiff <= 10)
        suspicion += 30;
    else if (speedDiff <= 30)
        suspicion += 15;

    if (cameraMatch >= 80)
        suspicion += 30;
    else if (cameraMatch >= 50)
        suspicion += 15;

    if (vehicleMatch >= 80)
        suspicion += 25;
    else if (vehicleMatch >= 50)
        suspicion += 10;

    suspicion += evidence * 10;

    if (alibi == 1)
        suspicion -= 40;

    if (suspicion < 0)
        suspicion = 0;
    if (suspicion > 100)
        suspicion = 100;

    return suspicion;
}

int findPrimeSuspect(double suspicion[], int evidence[],
                     int cameraMatch[], int size)
{
    int prime = 0;

    for (int i = 1; i < size; i++)
    {
        if (suspicion[i] > suspicion[prime])
        {
            prime = i;
        }
        else if (suspicion[i] == suspicion[prime])
        {
            if (evidence[i] > evidence[prime])
            {
                prime = i;
            }
            else if (evidence[i] == evidence[prime])
            {
                if (cameraMatch[i] > cameraMatch[prime])
                {
                    prime = i;
                }
            }
        }
    }
    return prime;
}

int findCriticalSegment(int segmentSpeed[], int speedLimit[],
                        int danger[], int size)
{
    int critical = 0;

    int overSpeed = segmentSpeed[0] - speedLimit[0];
    if (overSpeed < 0)
        overSpeed = 0;
    int maxRisk = overSpeed * 2 + danger[0] * 5;

    for (int i = 1; i < size; i++)
    {
        overSpeed = segmentSpeed[i] - speedLimit[i];
        if (overSpeed < 0)
            overSpeed = 0;

        int riskScore = overSpeed * 2 + danger[i] * 5;

        if (riskScore > maxRisk)
        {
            maxRisk = riskScore;
            critical = i;
        }
    }

    return critical;
}

string classifySuspicion(double suspicion)
{
    if (suspicion >= 80)
        return "PRIME SUSPECT";
    else if (suspicion >= 60)
        return "HIGHLY SUSPICIOUS";
    else if (suspicion >= 40)
        return "SUSPICIOUS";
    else if (suspicion >= 20)
        return "PERSON OF INTEREST";
    return "LOW SUSPICION";
}

int main()
{
    const int MAX_SIZE = 5;

    int M;
    int segmentSpeed[MAX_SIZE], speedLimit[MAX_SIZE], danger[MAX_SIZE];

    cin >> M;
    for (int i = 0; i < M; i++)
        cin >> segmentSpeed[i] >> speedLimit[i] >> danger[i];

    int N;
    int speed[MAX_SIZE], alibi[MAX_SIZE], cameraMatch[MAX_SIZE];
    int vehicleMatch[MAX_SIZE], evidence[MAX_SIZE];
    double suspicion[MAX_SIZE];

    cin >> N;
    for (int i = 0; i < N; i++)
        cin >> speed[i] >> alibi[i] >> cameraMatch[i] >> vehicleMatch[i] >> evidence[i];

    int criticalSegment = findCriticalSegment(
        segmentSpeed, speedLimit, danger, M);

    double averageSpeed = calculateAverageSpeed(segmentSpeed, M);
    int maxSpeed = findMaxSpeed(segmentSpeed, M);

    double blackRiderSpeed =
        averageSpeed * 0.4 + maxSpeed * 0.6;

    for (int i = 0; i < N; i++)
    {
        suspicion[i] = calculateSuspicion(
            speed[i], blackRiderSpeed, cameraMatch[i],
            vehicleMatch[i], evidence[i], alibi[i]);
    }

    int primeSuspect =
        findPrimeSuspect(suspicion, evidence, cameraMatch, N);

    cout << fixed << setprecision(1);

    cout << "[Scene 1] Critical Segment: "
         << criticalSegment + 1 << "\n";

    cout << "[Scene 2] Estimated Black Rider Speed: "
         << blackRiderSpeed << " km/h\n";

    for (int i = 0; i < N; i++)
    {
        cout << "[Scene 3] Suspect " << i + 1
             << ": " << suspicion[i]
             << " - " << classifySuspicion(suspicion[i]) << "\n";
    }

    cout << "[Scene 4] Prime Suspect: Suspect "
         << primeSuspect + 1 << "\n";
    cout << "Suspicion Score: "
         << suspicion[primeSuspect] << "\n";

    if (suspicion[primeSuspect] >= 80 && evidence[primeSuspect] >= 2 && cameraMatch[primeSuspect] >= 70)
    {
        cout << "[Scene 5] CASE SOLVED\n";
        cout << "The Black Rider has been identified.\n";
    }
    else if (suspicion[primeSuspect] >= 60)
    {
        cout << "[Scene 5] MORE EVIDENCE REQUIRED\n";
    }
    else
    {
        cout << "[Scene 5] INVESTIGATION CONTINUES\n";
    }

    return 0;
}
