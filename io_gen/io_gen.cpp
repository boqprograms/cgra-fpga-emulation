#include <iostream>
#include <fstream>
#include <vector>
#include <sstream>


struct Pin {
    std::string pinName;
    int layer;
};


std::vector<Pin> leftPins, topPins, rightPins, bottomPins;

void printPins(std::vector<Pin> pinList){
    for(int i = 0; i < pinList.size(); i++){
        std::cout << "\t(pin name=\"" << pinList[i].pinName 
                    <<"\"\tlayer="<< pinList[i].layer<<")\n";
    }
}

void addPin(const std::string& side, const std::string& name, int layer) {
    if (side == "left") {
        leftPins.push_back({name, layer});
    } else if (side == "top") {
        topPins.push_back({name, layer});
    } else if (side == "right") {
        rightPins.push_back({name, layer});
    } else if (side == "bottom") {
        bottomPins.push_back({name, layer});
    } else {
        std::cout << "Invalid placement specified.";
        exit(1);
    }
}

void processPin(const std::string& side, const std::string& pin, int layer) {
    auto l = pin.find('[');
    auto r = pin.find(']');

    // BUS PIN

    if (l != std::string::npos && r != std::string::npos) {
        std::string base = pin.substr(0, l);
        std::string range = pin.substr(l + 1, r - l - 1);

        int msb, lsb;
        char colon;
        std::stringstream ss(range);
        ss >> msb >> colon >> lsb;

        for (int i = lsb; i <= msb; i++) {
            addPin(side, base + "[" + std::to_string(i) + "]", layer);
        }
    }
    // SINGLE PIN
    else {
        addPin(side, pin, layer);
    }
}




void printLeft(){
    std::cout << "\t(left\n";
    printPins(leftPins);
    std::cout << "\t)\n";
}

void printTop(){
    std::cout << "\t(top\n";
    printPins(topPins);
    std::cout << "\t)\n";
}

void printRight(){
    std::cout << "\t(right\n";
    printPins(rightPins);
    std::cout << "\t)\n";
}

void printBottom(){
    std::cout << "\t(bottom\n";
    printPins(bottomPins);
    std::cout << "\t)\n";
}



int main(int argc, char *argv[]){
    
    if (argc != 2) {
        std::cout << "Usage: " << argv[0] << " <input file>\n";
        exit(1);
    }

    std::ifstream infile(argv[1]);

    if (!infile) {
        std::cerr << "Error: could not open file " << argv[1] << "\n";
        return 1;
    }


    std::string side, pin;
    int layer;

    while (infile >> side >> pin >> layer) {
        processPin(side, pin, layer);
    }


    //Print Header
    std::cout << "(globals\n\tversion =3\n\tio_order = default\n)\n";

    std::cout << "(iopin\n";
    
    printLeft();
    printTop();
    printRight();
    printBottom();

    std::cout << ")";


    
}





