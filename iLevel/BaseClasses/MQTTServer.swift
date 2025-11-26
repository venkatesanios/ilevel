//
//  MQTTServer.swift
//  iLevel
//
//  Created by mac Air New on 4/27/22.
//

import UIKit
import CocoaMQTT

class MQTTServer: NSObject,UNUserNotificationCenterDelegate {
    
    static let sharedInstanceMqtt = MQTTServer()
    let defaultHost = "3.0.229.165"
    var mqtt: CocoaMQTT?
    let userNotificationCenter = UNUserNotificationCenter.current()
    var connectivitycall : Bool?
    public func mqttSetting()
    {
        print("defaultHost",defaultHost)
        let clientID = "CocoaMQTT-" + String(ProcessInfo().processIdentifier)
 
        print("clientID",clientID)
        //let websocket = CocoaMQTTWebSocket(uri: "/mqtt")
        mqtt = CocoaMQTT(clientID: clientID, host: defaultHost , port: 1883)//3.0.229.165
        mqtt!.logLevel = .debug
        mqtt!.username = UserDefaults.standard.string(forKey: "MQTTUSR") ?? "niagara"
        mqtt!.password = UserDefaults.standard.string(forKey: "MQTTPAS") ?? "niagara@123"
        mqtt!.keepAlive = 15
        mqtt!.willMessage?.retained = false
        //mqtt!.allowUntrustCACertificate = true
        mqtt!.delegate = self
        mqtt!.autoReconnect = true
        mqtt!.cleanSession = true
        mqtt!.ping()
    
    }
    
    public func mqttConnect()
    {
        _ = mqtt!.connect()
    }
    
    public func disconnect() {
          mqtt!.disconnect()
    }
    public func subscribemqtt(imeino: String) {
       //  mqtt!.subscribe("tweet")
         mqtt!.subscribe("tweet/\(imeino)")
        print("subscribe Topic: tweet/\(imeino)")
    }
}

extension MQTTServer: CocoaMQTTDelegate {

    // Optional ssl CocoaMQTTDelegate
    func mqtt(_ mqtt: CocoaMQTT, didReceive trust: SecTrust, completionHandler: @escaping (Bool) -> Void) {
        print("trust: \(trust)")
        completionHandler(true)
    }

    func mqtt(_ mqtt: CocoaMQTT, didConnectAck ack: CocoaMQTTConnAck)
    {
        print("ack: \(ack)")
        if ack == .accept {
            
            let DeviceId = UserDefaults.standard.value(forKey: "DeviceId") as? String ?? ""
            print("DeviceId:",DeviceId)
            let MqttTopic = UserDefaults.standard.value(forKey: "MqttTopic") as? String ?? ""
            if((MqttTopic ).elementsEqual("Location"))
            {
                mqtt.subscribe("tweet/\(DeviceId)")
                print("if get-tweet-response/\(DeviceId)")
              
                NotificationCenter.default.post(name: Notification.Name("mqttConnected"), object: nil)
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                {
                   // mqtt.subscribe("tweet/864180050112494", qos: .qos1)
                    //mqtt.subscribe("tweet/\(DeviceId)", qos: CocoaMQTTQoS.qos1)
                }
            }
            else
            {
                 
                 //print("else get-tweet-response/\(DeviceId)")
            }
           // mqtt.subscribe("tweet")
        }
    }

    func mqtt(_ mqtt: CocoaMQTT, didStateChangeTo state: CocoaMQTTConnState) {
        print("new state: \(state)")
        let newstate = String(format:"\(state)")
        if(newstate == "connected")
       {
           connectivitycall = true
       }else{
           connectivitycall = false
       }
    }

    func mqtt(_ mqtt: CocoaMQTT, didPublishMessage message: CocoaMQTTMessage, id: UInt16) {
        print("message: \(message.string!.description), id: \(id)")
    }

    func mqtt(_ mqtt: CocoaMQTT, didPublishAck id: UInt16) {
        print("id: \(id)")
    }

    func mqtt(_ mqtt: CocoaMQTT, didReceiveMessage message: CocoaMQTTMessage, id: UInt16 ) {
        //print("message: \(message.string!.description), id: \(id)")
        print("message: \(message.string!)")
          let msg = message.string!
        var dictonary: NSDictionary?
        if let data = msg.data(using: String.Encoding.utf8) {
          //  print("data",data)
            do {
                dictonary =  try JSONSerialization.jsonObject(with: data, options: []) as? NSDictionary
                 
            }
            catch let error as NSError {
                print(error)
            }
        }
        var checksms = dictonary?.value(forKey: "mC") as? String
        var msgcm = dictonary?.value(forKey: "cM") as? String
        var unitid = dictonary?.value(forKey: "cC") as? String ?? ""

        if(checksms == "SMS")
       {
            self.userNotificationCenter.delegate = self

               self.requestNotificationAuthorization()
             var attachement : UNNotificationAttachment!
            
               attachement = try! UNNotificationAttachment(identifier: "image",url: Bundle.main.url(forResource: "icon_ilevel", withExtension: "png")!,options: nil)
           
            let  trigger = UNTimeIntervalNotificationTrigger(timeInterval: 1,repeats: false )
                            let content = UNMutableNotificationContent()
                            content.title = "I-Level\(unitid)"
            content.body = msgcm ?? ""
                            content.sound = UNNotificationSound.default
               UNUserNotificationCenter.current().delegate = self
           content.attachments = [ attachement ]
           let request = UNNotificationRequest(
               identifier: "identifier",
               content: content,
               trigger: trigger
           )
           UNUserNotificationCenter.current().add(request, withCompletionHandler: { error in
               if error != nil {
                }
               else
               {
                   print("notification set up successfully")
               }
           })
       }

        NotificationCenter.default.post(name: Notification.Name("LocationUpdate"), object: (message.string!))

        
        //NotificationCenter.default.post(name: Notification.Name("LocationUpdate"), object: nil)
    }
 
    
    func requestNotificationAuthorization() {
        print("requestNotificationAuthorization call")
        let authOptions = UNAuthorizationOptions.init(arrayLiteral: .alert, .badge, .sound)
        
        self.userNotificationCenter.requestAuthorization(options: authOptions) { (success, error) in
            if let error = error {
                print("Error: ", error)
            }
        }
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse, withCompletionHandler completionHandler: @escaping () -> Void) {
        completionHandler()
    }

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification, withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.alert, .badge, .sound])
    }
    
    
    func mqtt(_ mqtt: CocoaMQTT, didSubscribeTopics success: NSDictionary, failed: [String]) {
        print("subscribed: \(success), failed: \(failed)")
     }

    func mqtt(_ mqtt: CocoaMQTT, didUnsubscribeTopics topics: [String]) {
        print("topic: \(topics)")
    }

    func mqttDidPing(_ mqtt: CocoaMQTT) {
        print("")
    }

    func mqttDidReceivePong(_ mqtt: CocoaMQTT) {
        print("")
    }

    func mqttDidDisconnect(_ mqtt: CocoaMQTT, withError err: Error?) {
        print("\(err.debugDescription)")
        print("\(err)")
    }
}

