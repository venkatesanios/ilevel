//
//  PushNotificationSender.swift
//  FirebaseStarterKit 
//
//  Created by Florian Marcu on 1/28/19.
//  Copyright © 2019 Instamobile. All rights reserved.
//

import UIKit

class PushNotificationSender {
    func sendPushNotification(to token: String, title: String, body: String) {
        
        //domain url 
        let urlString = "https://ilevel-c61bd.firebaseio.com"
        //"https://niagara-db321.firebaseio.com"
        //https://niagaradripirrig-1574334291121.firebaseio.com
        let url = NSURL(string: urlString)!
        let paramString: [String : Any] = ["to" : token,
                                           "notification" : ["title" : title, "body" : body],
                                           "data" : ["user" : "test_id"]
        ]

        let request = NSMutableURLRequest(url: url as URL)
        request.httpMethod = "POST"
        print("paramString",paramString)
        request.httpBody = try? JSONSerialization.data(withJSONObject:paramString, options: [.prettyPrinted])
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("key=AAAACfBhu_Y:APA91bG-KOxQ37WewydMzHT9CakvJeap1dmcaea7IObrcFgmU_YsIOF4PVw6M9PXmGux0KK6t2eOaHIvuPfn6tdFRLhbXAnZzic6X1_dkakjbEoo5Myo8lNo_GbaSVwkkklmiiSrg0Gh", forHTTPHeaderField: "Authorization")
       //request.setValue("key=AAAAWFo2KFE:APA91bHBC32K-KHue22Q1lJ9stHmZ6PqAB-Q2xboDv0Y8mkX9aQqp21DsvYwMjii7QU6X2fcMJKPBg4W3JZa5eEPlMR64ia0DXNnKUEEoIOCyZ0JBO1aB8vD3Rp1ecjQczJEwoHsrHM1", forHTTPHeaderField: "Authorization")

        let task =  URLSession.shared.dataTask(with: request as URLRequest)  { (data, response, error) in
            do {
                if let jsonData = data {
                    if let jsonDataDict  = try JSONSerialization.jsonObject(with: jsonData, options: JSONSerialization.ReadingOptions.allowFragments) as? [String: AnyObject]
                    {
                         NSLog("Received data:\n\(jsonDataDict))")
                    }
                }
            } catch let err as NSError {
                print(err.debugDescription)
            }
        }
        task.resume()
    }
}
