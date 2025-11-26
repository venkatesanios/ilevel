//
//  OXTsettingTVController.swift
//  iLevel
//
//  Created by MAC Air on 30/03/22.
//

import UIKit
import CocoaMQTT

class OXTsettingTVController: UITableViewController,UNUserNotificationCenterDelegate {
    
     @IBOutlet weak var txtf_calltank: UITextField!
    @IBOutlet weak var txtf_ctTow: UITextField!
    @IBOutlet weak var txtf_ckOne: UITextField!
    @IBOutlet weak var txtf_cKTwo: UITextField!
    @IBOutlet weak var txtf_sRating: UITextField!
    @IBOutlet weak var txtf_cMeter: UITextField!
    @IBOutlet weak var txtf_tons: UITextField!
    @IBOutlet weak var txtf_setBar: UITextField!
    @IBOutlet weak var txtf_scBar: UITextField!
    @IBOutlet weak var txtf_mfOne: UITextField!
    @IBOutlet weak var txtf_mfTwo: UITextField!
    @IBOutlet weak var txtf_mfThree: UITextField!
    @IBOutlet weak var txtf_roLvl: UITextField!
    @IBOutlet weak var txtf_diMin: UITextField!
    @IBOutlet weak var txtf_diHour: UITextField!
    @IBOutlet weak var txtf_BV: UITextField!
    @IBOutlet weak var txtf_SV: UITextField!
     @IBOutlet weak var btn_gType: UIButton!
    
    @IBOutlet weak var btn_chartdatasend: UIButton!
    @IBOutlet weak var btn_chartdata: UIButton!
    @IBOutlet weak var btn_kilotype: UIButton!
    var gastype = String()
   var chartArr = NSMutableArray()
    var chartdataArr = NSMutableArray()
    var connectivitycall = false
    var MqttTimer: Timer?
     @IBOutlet weak var statusbtnmqtt: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Uncomment the following line to preserve selection between presentations
        // self.clearsSelectionOnViewWillAppear = false

        // Uncomment the following line to display an Edit button in the navigation bar for this view controller.
        // self.navigationItem.rightBarButtonItem = self.editButtonItem
        
         
            
        UserDefaults.standard.set("OXSettings", forKey: "MqttTopic")
        
        MQTTServer.sharedInstanceMqtt.mqttSetting()
        MQTTServer.sharedInstanceMqtt.mqttConnect()
        
        SKLoader.sharedInstance.show()
        getkiloltrData()
        geSettingsData()

    }
    @objc func mqttEvery40Secs(timer: Timer)
    {
        //connectivitycall = Mqttcall.connectivitycall()
        connectivitycall  = MQTTServer.sharedInstanceMqtt.connectivitycall ?? false

        print("Mqtt connectivitycall",connectivitycall)
 
        if(connectivitycall == true)
        {
            statusbtnmqtt.backgroundColor = .systemGreen
         }else{
            statusbtnmqtt.backgroundColor = .systemRed
         }
        
    }
    override func viewWillAppear(_ animated: Bool)
    {
        
        MQTTServer.sharedInstanceMqtt.mqttConnect()
           MqttTimer =  Timer.scheduledTimer(timeInterval: 10, target: self, selector: #selector(mqttEvery40Secs(timer:)), userInfo: nil, repeats: true)
    }
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
     }
    
    public func alertWithTextField(title: String? = nil, message: String? = nil, placeholder: String? = nil, completion: @escaping ((String) -> Void) = { _ in }) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField() { newTextField in
            newTextField.placeholder = placeholder
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion("")
        })
        alert.addAction(UIAlertAction(title: "Ok", style: .default) { action in
            if
                let textFields = alert.textFields,
                let tf = textFields.first,
                let result = tf.text
            { completion(result) }
            else
            { completion("") }
        })
        navigationController?.present(alert, animated: true)
    }
    
    @IBAction func back()
    {
        navigationController?.popViewController(animated: true)
    }
    func geSettingsData()
    {
        SKLoader.sharedInstance.show()
        
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/subuser/0/controller/\(UserDefaults.standard.integer(forKey: "ControllerID"))/menu/60/settings/435", params:nil, method: .GET, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    print("\n\njsonObject",jsonObject)

                     if let json = jsonObject as? [String: Any]
                    {
                        DispatchQueue.main.async
                        { [self] in
                           
                            let data = json["data"] as? NSArray
                            
                            let sendData = data!.value(forKey: "sendData")
                            let jsonSortString = (sendData as? [String])?.first ?? "No Value"
                            let sendDataSrd = Data(jsonSortString.utf8)
                            do {
                                if let json = try JSONSerialization.jsonObject(with: sendDataSrd, options: []) as? [String: Any]
                                {
                                    for (key, value) in json
                                    {
                                        if key == "dayCalTank"
                                        {
                                            let result = (value as! String).split(separator: ",")
                                            
                                            if (result.count>0)
                                            {
                                                let myInt1 = (result[0] as NSString).floatValue
                                                let myInt2 = (result[1] as NSString).floatValue
                                                
                                                let val1 = myInt1/100000
                                                let val2 = myInt2/100000
                                                
                                                txtf_calltank.text = String(format: "%.5f", val1)
                                                txtf_ctTow.text = String(format: "%.5f", val2)
                                            }
                                            else
                                            {
                                            }
                                        }
                                        else if key == "calLiter"
                                        {
                                            let result = (value as! String).split(separator: ",")
                                            
                                            if (result.count>0)
                                            {
                                                txtf_ckOne.text = String(result[0])
                                                txtf_cKTwo.text = String(result[1])
                                            }
                                            else{
                                            }
                                        }
                                        else if key == "dayCount"
                                        {
                                            txtf_sRating.text = value as? String
                                        }
                                        else if key == "cubicMeter"
                                        {
                                            txtf_cMeter.text = value as? String
                                        }
                                        else if key == "tons"
                                        {
                                            let tonval = value as? String ?? "0.0,0"
                                            let cmstr = tonval.components(separatedBy: ",")

                                            txtf_tons.text = cmstr[0]
                                            if(cmstr.count > 1)
                                            {
                                            setkiloType(type: (cmstr[1] as? String ?? "0")!)
                                            }
                                            else
                                            {
                                             setkiloType(type: "0")

                                            }

                                        }
                                        else if key == "calBar"
                                        {
                                            txtf_setBar.text = value as? String
                                        }
                                        else if key == "calBar1"
                                        {
                                            txtf_scBar.text = value as? String
                                        }
                                        else if key == "mFactor1"
                                        {
                                            txtf_mfOne.text = value as? String
                                        }
                                        else if key == "mFactor2"
                                        {
                                            txtf_mfTwo.text = value as? String
                                        }
                                        else if key == "mFactor3"
                                        {
                                            txtf_mfThree.text = value as? String
                                        }
                                        else if key == "dayReorder"
                                        {
                                            txtf_roLvl.text =  value as? String
                                        }
                                        else if key == "hour"
                                        {
                                            txtf_diHour.text = value as? String
                                        }
                                        else if key == "minutes"
                                        {
                                            txtf_diMin.text = value as? String
                                        }
                                        else if key == "batteryVolt"
                                        {
                                            txtf_BV.text = value as? String
                                        }
                                        else if key == "solarVolt"
                                        {
                                            txtf_SV.text = value as? String
                                        }
                                        else if key == "gasType"
                                        {
                                            setGasType(type: (value as? String ?? gastype)!)
                                        }
                                        else if key == "chartData"
                                        {
                                            print("chartdata",value)
                                            chartdataType1(type:  (value as? String ?? ""))
                                            btn_chartdata.titleLabel?.text = value as? String ?? ""
                                            
                                         }
                                        else if key == "gasType"
                                        {
                                            gastype = value as? String ?? "0"
                                         }
                                        else{
                                        //chartdataType1(type: <#T##String#>)(type: (value as? String)!)
                                        }
                                    }
                                    
                                    SKLoader.sharedInstance.hide()
                                }
                            } catch let error as NSError {
                                print("Failed to load: \(error.localizedDescription)")
                            }
                        }
                    }
                }
                else{
                    //call fail
                }
            }
            catch
            {
                print("JSONSerialization error:", error)
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
        })
        
    }
    func getkiloltrData()
    {
        SKLoader.sharedInstance.show()
  //  http://3.1.62.165:8080/api/v1/kiloliter/getTypeAll
  //  http://192.168.1.129:8080/api/v1/kiloliter/getTypeAll
        ClientService.sharedInstance.makeAPICall(url: "kiloliter/getTypeAll", params:nil, method: .GET, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                     if let json = jsonObject as? [String: Any]
                    {
                         self.chartArr.removeAllObjects()
                         self.chartdataArr.removeAllObjects()
                        DispatchQueue.main.async
                        { [self] in
                             
                            let data = json["data"] as? NSArray
                            for object in data as! Array<Any>
                            {
                                self.chartArr.add((object as AnyObject).value(forKey: "kiloLiterType") as? String)
 
                                self.chartdataArr.add((object as AnyObject).value(forKey: "kiloLiterData") as? String)
                             }
                            print("for self.chartArr",self.chartArr)
                            self.chartdataType1(type: "0")
                          }
                         //self.chartdataType1(type: "0")
                         print("\n\nself.chartdataArr",self.chartdataArr)
                         print("\n\nself.chartArr",self.chartArr)
                    }
                }
                else{
                    //call fail
                }
            }
            catch
            {
                print("JSONSerialization error:", error)
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
        })
        
    }
    func setGasType(type:String)
    {
        let optionsClosure = { (action: UIAction) in
             print(action.title)
        }
        
        if(type.elementsEqual("1") || type.elementsEqual(""))
        {
            btn_gType.menu = UIMenu(children: [
                UIAction(title: "O₂", state: .on, handler: optionsClosure),
                UIAction(title: "Ar", handler: optionsClosure),
                 UIAction(title: "CO₂", handler: optionsClosure),
                 UIAction(title: "N₂", handler: optionsClosure),
                 UIAction(title: "N₂O", handler: optionsClosure),
               ])
        }
        else if(type.elementsEqual("2"))
        {
            btn_gType.menu = UIMenu(children: [
                UIAction(title: "O₂", handler: optionsClosure),
                UIAction(title: "Ar", state: .on, handler: optionsClosure),
                 UIAction(title: "CO₂", handler: optionsClosure),
                 UIAction(title: "N₂", handler: optionsClosure),
                 UIAction(title: "N₂O", handler: optionsClosure),
               ])
        }
        else if(type.elementsEqual("3"))
        {
            btn_gType.menu = UIMenu(children: [
                UIAction(title: "O₂", handler: optionsClosure),
                UIAction(title: "Ar", handler: optionsClosure),
                 UIAction(title: "CO₂",state: .on, handler: optionsClosure),
                 UIAction(title: "N₂", handler: optionsClosure),
                 UIAction(title: "N₂O", handler: optionsClosure),
               ])
        }
        else if(type.elementsEqual("4"))
        {
            btn_gType.menu = UIMenu(children: [
                UIAction(title: "O₂", handler: optionsClosure),
                UIAction(title: "Ar", handler: optionsClosure),
                 UIAction(title: "CO₂", handler: optionsClosure),
                 UIAction(title: "N₂", state: .on, handler: optionsClosure),
                 UIAction(title: "N₂O", handler: optionsClosure),
               ])
        }
        else
        {
            btn_gType.menu = UIMenu(children: [
                UIAction(title: "O₂", handler: optionsClosure),
                UIAction(title: "Ar", handler: optionsClosure),
                 UIAction(title: "CO₂", handler: optionsClosure),
                 UIAction(title: "N₂", handler: optionsClosure),
                 UIAction(title: "N₂O", state: .on, handler: optionsClosure),
               ])
        }
        
    }
    func setkiloType(type:String)
    {
        let optionsClosure = { (action: UIAction) in
             print(action.title)
        }
        
        if(type.elementsEqual("1") || type.elementsEqual(""))
        {
            btn_kilotype.menu = UIMenu(children: [
                UIAction(title: "Vertical Old Model", state: .on, handler: optionsClosure),
                UIAction(title: "Vertical With Chart", handler: optionsClosure),
                 UIAction(title: "Horizontal", handler: optionsClosure),
                 UIAction(title: "App Mode (mmWc)", handler: optionsClosure),
                ])
        }
        else if(type.elementsEqual("2"))
        {
            btn_kilotype.menu = UIMenu(children: [
                UIAction(title: "Vertical Old Model", handler: optionsClosure),
                UIAction(title: "Vertical With Chart", state: .on, handler: optionsClosure),
                 UIAction(title: "Horizontal", handler: optionsClosure),
                 UIAction(title: "App Mode (mmWc)", handler: optionsClosure),
                ])
        }
        else if(type.elementsEqual("3"))
        {
            btn_kilotype.menu = UIMenu(children: [
                UIAction(title: "Vertical Old Model", handler: optionsClosure),
                UIAction(title: "Vertical With Chart", handler: optionsClosure),
                 UIAction(title: "Horizontal",state: .on, handler: optionsClosure),
                 UIAction(title: "App Mode (mmWc)", handler: optionsClosure),
                ])
        }
         else
        {
            btn_kilotype.menu = UIMenu(children: [
                UIAction(title: "Vertical Old Model", handler: optionsClosure),
                UIAction(title: "Vertical With Chart", handler: optionsClosure),
                 UIAction(title: "Horizontal", handler: optionsClosure),
                 UIAction(title: "App Mode (mmWc)", state: .on, handler: optionsClosure),
               ])
        }
        
    }
    func chartdataType1(type:String)
    {
         let optionsClosure = { (action: UIAction) in
             print(action.title)
         }
        var actionTitle = String()
         let typeint = Int(type)
         var actionArr = [UIMenuElement]()
        print(type,"chartdataArr:chartdataType1",chartdataArr)
        for i in 0..<chartdataArr.count{
            var actionsheet:UIAction!
            if(typeint == i)
            {
                actionsheet = UIAction(title: chartArr[i] as! String, state: .on, handler: optionsClosure)
                actionTitle = chartArr[i] as! String
            }
            else
            {
                
                actionsheet = UIAction(title: chartArr[i] as! String, handler: optionsClosure)
               }
 
            actionArr.append(actionsheet)
            if(type != "0" && type != nil)
            {
            if(type == chartArr[i] as! String )
            {
                print("type chartdataType1",type)
                actionsheet = UIAction(title: chartArr[i] as! String, state: .on, handler: optionsClosure)
                actionTitle = type

            }
            }
        }
        print("chartdataType1 actionArr:",actionArr)
        if(actionArr.count > 0){
       btn_chartdata.menu = UIMenu(children: actionArr)
        }
        else
        {
        getkiloltrData()
        }
        btn_chartdata.setTitle(actionTitle, for: .normal)
     }

    @IBAction func DTSend_Action(_ sender: Any)  {
        let DeviceId = UserDefaults.standard.value(forKey: "DeviceId") as! String
        
        let dt = userdatetimeformat()
        var param = [String:Any]()
        param["sentSms"] = dt
        
        let  jsonData = try? JSONSerialization.data(withJSONObject: param, options: .withoutEscapingSlashes)
        let JSONString = String(data: jsonData!, encoding: String.Encoding.utf8)!.replacingOccurrences(of: " ", with: "")
        
        print("JSONString",JSONString,DeviceId)
         MQTTServer.sharedInstanceMqtt.mqtt!.publish("get-tweet-response/\(DeviceId)", withString: JSONString, qos: .qos1)
        
 
    }
    
    
    @IBAction func SendOTStoServer(_ sender: Any)
    {
        print("tag val ",(sender as AnyObject).tag)
        var callTankValueOne = "0.00000"
        var callTankValueTwo = "0"
        var callKiloValueOne = "0"
        var callKiloValueTwo = "0"
        var sensorRating = "0000"
        var cubicMeter = "0.00000"
        var tone = "0.00000"
        var setBar = "00.000"
        var setCalBar = "0.00000"
        var mFactOne = "0.0"
        var mFactTwo = "0.0"
        var mFactThree = "0.0"
        var recordLevel = "00000"
        var hhValue = "00"
        var mmValue = "00"
        var batoryVolt = "0.00000"
        var solarVolt = "0.00000"
        var chartdata = "4KL"
 
         
        if (!txtf_calltank.text!.isEmpty)
        {
            callTankValueOne = txtf_calltank.text!.replacingOccurrences(of: ".", with: "", options: NSString.CompareOptions.literal, range: nil)
        }
        if (!txtf_ctTow.text!.isEmpty)
        {
            let text = txtf_ctTow.text!
            let resultPrefix = text.prefix(1)
            callTankValueTwo = String(resultPrefix)
        }
        if (!txtf_ckOne.text!.isEmpty)
        {
            callKiloValueOne = txtf_ckOne.text!.replacingOccurrences(of: ".", with: "", options: NSString.CompareOptions.literal, range: nil)
        }
        if (!txtf_cKTwo.text!.isEmpty)
        {
            callKiloValueTwo = txtf_cKTwo.text!
        }
        if (!txtf_sRating.text!.isEmpty)
        {
            sensorRating = txtf_sRating.text!
        }
        if (!txtf_cMeter.text!.isEmpty)
        {
            cubicMeter = txtf_cMeter.text!
        }
        if (!txtf_tons.text!.isEmpty)
        {
            tone = txtf_tons.text!
        }
        if (!txtf_setBar.text!.isEmpty)
        {
            setBar = txtf_setBar.text!
        }
        if (!txtf_scBar.text!.isEmpty)
        {
            setCalBar = txtf_scBar.text!.replacingOccurrences(of: ".", with: "", options: NSString.CompareOptions.literal, range: nil)
        }
        if (!txtf_mfOne.text!.isEmpty)
        {
            mFactOne = txtf_mfOne.text!
        }
        if (!txtf_mfTwo.text!.isEmpty)
        {
            mFactTwo = txtf_mfTwo.text!
        }
        if (!txtf_mfThree.text!.isEmpty)
        {
            mFactThree = txtf_mfThree.text!
        }
        if (!txtf_roLvl.text!.isEmpty)
        {
            recordLevel = txtf_roLvl.text!
        }
        if (!txtf_diMin.text!.isEmpty)
        {
            mmValue = txtf_diMin.text!
        }
        if (!txtf_diHour.text!.isEmpty)
        {
            hhValue = txtf_diHour.text!
        }
        if (!txtf_BV.text!.isEmpty)
        {
            batoryVolt = txtf_BV.text!
        }
        if (!txtf_SV.text!.isEmpty)
        {
            solarVolt = txtf_SV.text!
        }
        
        var gType = "0"
        var gVal = "0"
        var kiloType = "0"
        var kiloVal = "0"
        var sentSms = ""
        if (sender as AnyObject).tag==1
        {
            sentSms = "CALTANK,1,"+callTankValueOne+","+callTankValueTwo
        }
        else if (sender as AnyObject).tag==2
        {
            sentSms = "CALLTRS,1,"+callKiloValueOne+","+callKiloValueTwo
        }
        else if (sender as AnyObject).tag==3
        {
            print("btn_gType.titleLabel?.text",btn_gType.titleLabel?.text)
             if(btn_gType.titleLabel?.text ==  "O₂" )
            {
                gType = "1"
                gVal = "O2"
            }
            else if(btn_gType.titleLabel?.text == "Ar")
            {
                gType = "2"
                gVal = "Ar"
            }
            else if(btn_gType.titleLabel?.text == "CO₂" )
            {
                gType = "3"
                gVal = "CO2"
            }
            else if(btn_gType.titleLabel?.text == "N₂" )
            {
                gType = "4"
                gVal = "N2"
            }
            else
            {
                gType = "5"
                gVal = "N2o"
            }
             sentSms = "SENSORRATING,1,"+sensorRating+","+gType+","+gVal+","+cubicMeter+","+tone
        }
        else if (sender as AnyObject).tag==4
        {
           
            if((btn_kilotype.titleLabel?.text?.elementsEqual("Vertical Old Model")) != nil)
           {
                kiloType = "1"
                kiloVal = "Vertical Old Model"
           }
           else if((btn_kilotype.titleLabel?.text?.elementsEqual("Vertical With Chart")) != nil)
           {
               kiloType = "2"
               kiloVal = "Vertical With Chart"
           }
           else if((btn_kilotype.titleLabel?.text?.elementsEqual("Horizontal")) != nil)
           {
               kiloType = "3"
               kiloVal = "Horizontal"
           }
           else if((btn_kilotype.titleLabel?.text?.elementsEqual("App Mode (mmWc)")) != nil)
           {
               kiloType = "4"
               kiloVal = "App Mode (mmWc)"
           }
           else
           {
               kiloType = "0"
               kiloVal = "Vertical Old Model"
           }
            
            sentSms = "SENSORRATING,1,"+sensorRating+","+gType+","+gVal+","+cubicMeter+","+tone+","+kiloType

         }
        else if (sender as AnyObject).tag==5
        {
            sentSms = "SETCALIBBAR,1,"+setBar
        }
        else if (sender as AnyObject).tag==6
        {
            sentSms = "SETCALPRESSURE,1,"+setCalBar
        }
        else if (sender as AnyObject).tag==7
        {
            sentSms = "MRATIO,1,"+mFactOne+","+mFactTwo+","+mFactThree
        }
        else if (sender as AnyObject).tag==8
        {
            sentSms = "REORDERLEVEL,"+recordLevel
        }
        else if (sender as AnyObject).tag==9
        {
            sentSms = "DATAINTERVAL,"+hhValue+mmValue
        }
        else if (sender as AnyObject).tag==10
        {
            sentSms = "BATVOLTCAL,1,"+batoryVolt
        }
        else if (sender as AnyObject).tag==11
        {
            sentSms = "SOLARVOLTCAL,1,"+solarVolt
        }
        else if(sender as AnyObject).tag==12
        {
            print("tag val 12",chartArr)
                 for i in 0..<self.chartArr.count
                {
                    let title = self.chartArr[i] as! String
                if((btn_chartdata.titleLabel?.text) == title)
               {
                    print(title)
                     sentSms = self.chartdataArr[i] as! String
                    chartdata = self.chartArr[i] as! String
               }
                }
          }
        else if(sender as AnyObject).tag==13{
            sentSms = userdatetimeformat()
        }
            else{
            print("tag val 12",chartArr)
        }
        
        
        SKLoader.sharedInstance.show()
        print("before send gType",gVal, gType)
        var paramsDictionaryMain = [String:Any]()
        paramsDictionaryMain["menuSettingId"] = "435"
        paramsDictionaryMain["receivedData"] = ""
        paramsDictionaryMain["sentSms"] = sentSms
        
        var paramsDictionarySub = [String:Any]()
        paramsDictionarySub["type"] = "55"
        paramsDictionarySub["dayCount"] = sensorRating
        paramsDictionarySub["dayCount2"] = "0"
        paramsDictionarySub["dayCount3"] = "0"
        paramsDictionarySub["dayCount4"] = "0"
        paramsDictionarySub["dayCalTank"] = callTankValueOne+","+callTankValueTwo
        paramsDictionarySub["dayCalTank2"] = "0"
        paramsDictionarySub["dayCalTank3"] = "0"
        paramsDictionarySub["dayCalTank4"] = "0"
        paramsDictionarySub["dayReorder"] = recordLevel
        paramsDictionarySub["pressure"] = "00.0"
        paramsDictionarySub["pressure2"] = "00.0"
        paramsDictionarySub["pressure3"] = "00.0"
        paramsDictionarySub["pressure4"] = "00.0"
        paramsDictionarySub["hour"] = hhValue
        paramsDictionarySub["minutes"] = mmValue
        paramsDictionarySub["gas"] = gType
        paramsDictionarySub["gas2"] = ""
        paramsDictionarySub["gas3"] = ""
        paramsDictionarySub["gas4"] = ""
        paramsDictionarySub["totalTanks"] = ""
        paramsDictionarySub["calLiter"] = callKiloValueOne+","+callKiloValueTwo
        paramsDictionarySub["calBar"] = setBar
        paramsDictionarySub["calBar1"] = setCalBar
        paramsDictionarySub["mFactor1"] = mFactOne
        paramsDictionarySub["mFactor2"] = mFactTwo
        paramsDictionarySub["mFactor3"] = mFactThree
        paramsDictionarySub["toggleStatus"] = ""
        paramsDictionarySub["batteryVolt"] = batoryVolt
        paramsDictionarySub["solarVolt"] = solarVolt
        paramsDictionarySub["cubicMeter"] = cubicMeter
        paramsDictionarySub["tons"] = tone+","+kiloType
        paramsDictionarySub["chartData"] = chartdata
        paramsDictionarySub["gasType"] = gType
 
        var theJSONText = ""
        if let theJSONData = try? JSONSerialization.data(
            withJSONObject: paramsDictionarySub,
            options: []) {
            theJSONText = String(data: theJSONData,
                                 encoding: .ascii)!
        }
        
        paramsDictionaryMain["sendData"] = theJSONText
        

        ClientService.sharedInstance.makeAPICall(url: "user/\((UserDefaults.standard.integer(forKey: "UserID")))/subuser/0/controller/\((UserDefaults.standard.integer(forKey: "ControllerID")))/menu/60/settings", params:paramsDictionaryMain, method: .POST, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    if let json = jsonObject as? [String: Any]
                    {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                        {
                            self.showToast(message: (json["message"] as? String)!, seconds: 2.0)
                            SKLoader.sharedInstance.hide()
                            
                            let DeviceId = UserDefaults.standard.value(forKey: "DeviceId") as! String
                            
                            var param = [String:Any]()
                            param["sentSms"] = sentSms
                            
                            let  jsonData = try? JSONSerialization.data(withJSONObject: param, options: .prettyPrinted)
                            let JSONString = String(data: jsonData!, encoding: String.Encoding.utf8)!.replacingOccurrences(of: " ", with: "")
                             MQTTServer.sharedInstanceMqtt.mqtt!.publish("get-tweet-response/\(DeviceId)", withString: JSONString, qos: .qos1)
                        }
                    }
                }
                else{
                    //call fail
                }
            }
            catch
            {
                print("JSONSerialization error:", error)
                SKLoader.sharedInstance.hide()
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
               print("JSONSerialization failure error:", response as Any)
               SKLoader.sharedInstance.hide()
        })
        
    }

    func userdatetimeformat() -> String
    {
        let date = Date()
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yy/MM/dd/HH/mm/ss"
        let fromdatestr = dateFormatter.string(from: date)
        let dt = String(format:"DT,%@,",fromdatestr)
        print(dt)
        return dt
     }
    
    
    override func tableView(_ tableView: UITableView, willDisplayHeaderView view: UIView, forSection section: Int) {
        if let header = view as? UITableViewHeaderFooterView {
            header.textLabel?.textColor = .white
        }
    }
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 12
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        // #warning Incomplete implementation, return the number of rows
        return 1
    }

}
