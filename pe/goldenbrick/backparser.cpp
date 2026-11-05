#include <iostream>
#include <fstream>
#include <sstream>
#include <string>
#include <cmath>
#include <bitset>

using namespace std;

// Convert 16-bit binary string to float (FP16)
float binary16ToFloat(const string &bin) {
    if (bin.size() != 16) return NAN;

    unsigned short h = bitset<16>(bin).to_ulong();
    unsigned short s = (h >> 15) & 0x1;        // sign
    unsigned short e = (h >> 10) & 0x1F;       // exponent
    unsigned short f = h & 0x3FF;              // fraction

    float val;
    if (e == 0) {
        // Subnormal
        val = pow(2, -14) * (f / 1024.0);
    } else if (e == 31) {
        // Inf or NaN
        val = f ? NAN : INFINITY;
    } else {
        val = pow(2, e - 15) * (1 + f / 1024.0);
    }
    return s ? -val : val;
}

// Convert binary string to integer
long long binaryToInt(const string &bin) {
    return bitset<64>(bin).to_ullong();
}



int main(int argc, char* argv[]) {
    if (argc < 2) {
        cerr << "Error: input file required." << endl;
        return 1;
    }

    ifstream infile(argv[1]);
    if (!infile.is_open()) {
        cerr << "Error: could not open input file." << endl;
        return 1;
    }

    string line;
    while (getline(infile, line)) {
        istringstream iss(line);
        string token;

        while (iss >> token) {
            size_t eqPos = token.find('=');
            if (eqPos == string::npos) continue;

            string key = token.substr(0, eqPos);
            string val = token.substr(eqPos + 1);

            if (val.find('x') != string::npos) {
                cout << key << "=NaN\t";
            } else if (val.size() == 16) {
                // Try float conversion first
                float fval = binary16ToFloat(val);
                cout << key << "=" << fval << "\t";
            } else {
                // Treat as integer
                long long ival = binaryToInt(val);
                cout << key << "=" << ival << "\t";
            }
        }
        cout << endl;
    }

    infile.close();
    return 0;
}



