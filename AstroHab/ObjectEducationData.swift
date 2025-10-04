//
//  ObjectEducationData.swift
//  AstroHab
//
//  Created by Aboud Fialah on 04/10/2025.
//

import Foundation

struct ObjectEducationInfo {
    let name: String
    let purpose: String
    let nasaUsage: String
    let funFact: String
    let specs: String
    
    var fullDescription: String {
        """
        \(name)
        
        Purpose: \(purpose)
        
        NASA Usage: \(nasaUsage)
        
        Fun Fact: \(funFact)
        
        Specs: \(specs)
        """
    }
}

class ObjectEducationData {
    
    static let shared = ObjectEducationData()
    private init() {}
    
    // MARK: - Object Information
    
    private let objectDatabase: [String: ObjectEducationInfo] = [
        "Space Dome": ObjectEducationInfo(
            name: "🏠 Space Dome",
            purpose: "Main living zone for astronauts — safe, pressurized, and comfortable.",
            nasaUsage: "NASA plans lunar domes for Artemis missions to protect crews from radiation and micrometeorites.",
            funFact: "Future domes may be 3D printed from lunar soil!",
            specs: "10m diameter • Fits 4–6 crew"
        ),
        
        "Oxygen Farm": ObjectEducationInfo(
            name: "🌱 Oxygen Farm",
            purpose: "Grows plants to make oxygen and food for astronauts.",
            nasaUsage: "Similar systems are tested on the ISS and planned for Mars bases.",
            funFact: "One plant can make enough oxygen for a person per day!",
            specs: "Supports 2–3 people • 0.5 m³"
        ),
        
        "Oxygen Tank": ObjectEducationInfo(
            name: "💨 Oxygen Tank",
            purpose: "Stores backup breathable air for emergencies.",
            nasaUsage: "Used on all spacecraft — saved Apollo 13’s crew.",
            funFact: "Holds oxygen at 3000 PSI — 200× car tire pressure!",
            specs: "2000 L capacity • 24-hr backup"
        ),
        
        "Sleeping Bag": ObjectEducationInfo(
            name: "🛏️ Sleeping Bag",
            purpose: "Keeps astronauts stable while sleeping in zero gravity.",
            nasaUsage: "Used in ISS crew quarters for ~8 hours of sleep.",
            funFact: "No pillows needed — your head just floats!",
            specs: "2m × 0.8m • Ventilated design"
        ),
        
        "Solar Panel": ObjectEducationInfo(
            name: "☀️ Solar Panel",
            purpose: "Converts sunlight into energy for all habitat systems.",
            nasaUsage: "ISS panels make 120 kW; lunar bases will use solar during the 14-day day cycle.",
            funFact: "40% more efficient in space — no atmosphere!",
            specs: "5 kW • Powers small habitat"
        )
    ]
    
    // MARK: - Educational Topics
    
    let foodInSpace = """
    🍽️ Food in Space
    
    No kitchens or gravity — food is freeze-dried, rehydrated, and eaten with tortillas instead of bread.
    
    Fun Fact: Salt & pepper are liquids in space so they don’t float away!
    """
    
    let habitatCapacity = """
    👥 Habitat Capacity
    
    NASA suggests ~25–50 m³ per astronaut.  
    More crew = more resources, but better teamwork.
    
    Fun Fact: The ISS holds 6 people with 388 m³ total space!
    """
    
    // MARK: - Public Methods
    
    func getInfo(for objectName: String) -> ObjectEducationInfo? {
        objectDatabase[objectName]
    }
    
    func getTopic(_ topic: String) -> String {
        switch topic.lowercased() {
        case "food":
            return foodInSpace
        case "capacity":
            return habitatCapacity
        default:
            return "Educational content not available for this topic."
        }
    }
}
