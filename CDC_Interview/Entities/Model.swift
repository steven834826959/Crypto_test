import Foundation

enum Tag: String, Decodable {
    case deposit = "deposit"
    case withdrawal = "withdrawal"
}

struct USDPrice: Decodable {
    struct Price: Decodable, Identifiable {
        let id: Int
        let name: String
        let usd: Decimal
        let tags: [Tag]
    }

    let data: [Price]
}

struct AllPrice: Decodable {
    struct Price: Decodable, Identifiable {
        struct PriceRecord: Decodable {
            let usd: Decimal
            let eur: Decimal
        }
        
        let id: Int
        let name: String
        let price: PriceRecord
        let tags: [Tag]
    }

    let data: [Price]
}

// MARK: handle new model to contain USD & ALL price
struct CryptoPriceModel: Identifiable {
    let id: Int
    let name: String
    let usd: Decimal
    let eur: Decimal? // make a optional value to judge if contains eur value
    let tags: [Tag]
    
    // add two initial method, easy to convert to CryptoPriceModel
    init(from usdPrice: USDPrice.Price) {
        self.id = usdPrice.id
        self.name = usdPrice.name
        self.usd = usdPrice.usd
        self.eur = nil // set nil shows only usd displayed
        self.tags = usdPrice.tags
    }
    
    init(from allPrice: AllPrice.Price) {
        self.id = allPrice.id
        self.name = allPrice.name
        self.usd = allPrice.price.usd
        self.eur = allPrice.price.eur
        self.tags = allPrice.tags
    }
}
