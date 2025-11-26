//
//  SubUserDetailVC.swift
//  iLevel
//
//  Created by mac Air New on 4/23/22.
//

import UIKit

class SubUserDetailVC: UIViewController,UITableViewDelegate,UITableViewDataSource, UITextFieldDelegate {
    @IBOutlet weak var lbl_suCode: UILabel!
    @IBOutlet weak var tf_suMobNumber: UITextField!
    @IBOutlet weak var tf_suName: UITextField!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet weak var btn_Delete: UIButton!
    var arrCntrlList = NSArray()
    var subUserId = 0
    var checked: [Bool] = []
    
    //priv class value
    var SubUsrCode = "0"
    var shareUserId = 0
    var UsrName = ""
    var UsrPhNumber = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationItem.title = "Add Sub-User"
        
        lbl_suCode.text = SubUsrCode
        tf_suName.text = UsrName
        tf_suMobNumber.text = UsrPhNumber
        
        getControllerList()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func cancelAction()
    {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func syncMNAction()
    {
        if (tf_suMobNumber.text?.isEmpty ?? true) {
            let alert = UIAlertController(title: "Sub-User", message: "Please enter the Sub-User Mobile Number and try again", preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
        else
        {
            SKLoader.sharedInstance.show()
            ClientService.sharedInstance.makeAPICall(url: "user/\(tf_suMobNumber.text ?? "0")/details", params:nil, method: .GET, success:
            { (data, response, error) in
                do
                {
                    if(response?.statusCode==200)
                    {
                        let jsonObject = try JSONSerialization.jsonObject(with: data!)
                        if let json = jsonObject as? [String: Any]
                        {
                            let res_code = json["code"] as? Int64
                            if(res_code==200)
                            {
                                DispatchQueue.main.async
                                { [self] in
                                    let data = json["data"] as? AnyObject
                                    subUserId = (data?.object(forKey: "subUserId") as! Int)
                                    tf_suName.text = (data?.object(forKey: "userName") as! String)
                                    SKLoader.sharedInstance.hide()
                                    showToast(message: "Sub-User Phone Number added successfully", seconds: 2.0)
                                }
                            }
                            else{
                                //no record found
                                DispatchQueue.main.async
                                {
                                    SKLoader.sharedInstance.hide()
                                    self.showToast(message: (json["message"] as? String)!, seconds: 3.0)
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
    }
    
    @IBAction func deleteAction()
    {
        SKLoader.sharedInstance.show()
        
        let numberOfTrue = checked.reduce(0) { $0 + ($1 ? 1 : 0) }
        if numberOfTrue>0
        {
            SKLoader.sharedInstance.show()
            
            var paramsDictionary = [String:Any]()
            
            let trueIdxs = checked.enumerated().filter { $1 }.map { $0.0 }
            var jsonArray: [[String: Any]] = [[String: Any]]()
            for index in trueIdxs
            {
                let userDeviceId = ((arrCntrlList[index] as AnyObject).value(forKey: "userDeviceId") as? Int)!
                let json = (["userDeviceId": userDeviceId, "sms":"" ] as [String : Any])
                jsonArray.append(json)
            }
            
            paramsDictionary["sentSms"] = jsonArray

            ClientService.sharedInstance.makeAPICall(url: "user/\((UserDefaults.standard.integer(forKey: "UserID")))/shareuser/\(shareUserId)", params:paramsDictionary, method: .PUT, success:
            { (data, response, error) in
                do
                {
                    if(response?.statusCode==200)
                    {
                        let jsonObject = try JSONSerialization.jsonObject(with: data!)
                        if let json = jsonObject as? [String: Any]
                        {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                            { [self] in
                                showToast(message: (json["message"] as? String)!, seconds: 2.0)
                                SKLoader.sharedInstance.hide()
                                
                                let res_code = json["code"] as? Int64
                                if(res_code==200)
                                {
                                    UserDefaults.standard.set(true, forKey: "Refresh")
                                }
                                else{
                                    UserDefaults.standard.set(false, forKey: "Refresh")
                                }
                                
                                DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(3), execute: {
                                    self.navigationController?.popViewController(animated: true)
                                })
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
        else {
            let alert = UIAlertController(title: "Sub-User", message: "Please select any one group to acces this user", preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    @IBAction func submitAction()
    {
        if (tf_suMobNumber.text?.isEmpty ?? true || tf_suName.text?.isEmpty ?? true) {
            let alert = UIAlertController(title: "Sub-User", message: "Please enter the Sub-User Mobile Number and Name", preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
        else
        {
            if shareUserId==0
            {
                //new user
                if subUserId==0
                {
                    //phone number not sync
                    let alert = UIAlertController(title: "Sub-User", message: "Please Sync the Sub-User Mobile Number to server and try again", preferredStyle: UIAlertController.Style.alert)
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else
                {
                    //post param for add new user
                    let numberOfTrue = checked.reduce(0) { $0 + ($1 ? 1 : 0) }
                    if numberOfTrue>0
                    {
                        SKLoader.sharedInstance.show()
                        
                        var paramsDictionary = [String:Any]()
                        paramsDictionary["userId"] = "\((UserDefaults.standard.integer(forKey: "UserID")))"
                        paramsDictionary["subUserCode"] = lbl_suCode.text
                        paramsDictionary["subUserId"] = "\(subUserId)"
                        paramsDictionary["dndStatus"] = 0
                        
                        let trueIdxs = checked.enumerated().filter { $1 }.map { $0.0 }
                        
                        var jsonArray: [[String: Any]] = [[String: Any]]()
                        for index in trueIdxs
                        {
                            let userDeviceId = ((arrCntrlList[index] as AnyObject).value(forKey: "userDeviceId") as? Int)!
                            let json = (["userDeviceId": userDeviceId, "sms":"" ] as [String : Any])
                            jsonArray.append(json)
                        }
                        
                        paramsDictionary["controllerList"] = jsonArray

                        ClientService.sharedInstance.makeAPICall(url: "user/share/controller", params:paramsDictionary, method: .POST, success:
                        { (data, response, error) in
                            do
                            {
                                if(response?.statusCode==200)
                                {
                                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                                    if let json = jsonObject as? [String: Any]
                                    {
                                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                                        { [self] in
                                            showToast(message: (json["message"] as? String)!, seconds: 2.0)
                                            SKLoader.sharedInstance.hide()
                                            
                                            let res_code = json["code"] as? Int64
                                            if(res_code==200)
                                            {
                                                UserDefaults.standard.set(true, forKey: "Refresh")
                                            }
                                            else{
                                                UserDefaults.standard.set(false, forKey: "Refresh")
                                            }
                                            
                                            DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(3), execute: {
                                                self.navigationController?.popViewController(animated: true)
                                            })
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
                    else {
                        let alert = UIAlertController(title: "Sub-User", message: "Please select any one group to acces this user", preferredStyle: UIAlertController.Style.alert)
                        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                }
            }
            else
            {
                //old user so update access
                let numberOfTrue = checked.reduce(0) { $0 + ($1 ? 1 : 0) }
                if numberOfTrue>0
                {
                    SKLoader.sharedInstance.show()
                    
                    var paramsDictionary = [String:Any]()
                    paramsDictionary["userId"] = "\((UserDefaults.standard.integer(forKey: "UserID")))"
                    paramsDictionary["subUserCode"] = lbl_suCode.text
                    paramsDictionary["subUserId"] = "\(subUserId)"
                    paramsDictionary["shareUserId"] = "\(shareUserId)"
                    
                    let trueIdxs = checked.enumerated().filter { $1 }.map { $0.0 }
                    var jsonArray: [[String: Any]] = [[String: Any]]()
                    for index in trueIdxs
                    {
                        let userDeviceId = ((arrCntrlList[index] as AnyObject).value(forKey: "userDeviceId") as? Int)!
                        let json = (["userDeviceId": userDeviceId, "eSms":"", "dndStatus":0,"dndSms":"",  ] as [String : Any])
                        jsonArray.append(json)
                    }
                    
                    paramsDictionary["controllerList"] = jsonArray
                    
                    ClientService.sharedInstance.makeAPICall(url: "user/share/controller", params:paramsDictionary, method: .PUT, success:
                    { (data, response, error) in
                        do
                        {
                            if(response?.statusCode==200)
                            {
                                let jsonObject = try JSONSerialization.jsonObject(with: data!)
                                if let json = jsonObject as? [String: Any]
                                {
                                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                                    { [self] in
                                        showToast(message: (json["message"] as? String)!, seconds: 2.0)
                                        SKLoader.sharedInstance.hide()
                                        
                                        let res_code = json["code"] as? Int64
                                        if(res_code==200)
                                        {
                                            UserDefaults.standard.set(true, forKey: "Refresh")
                                        }
                                        else{
                                            UserDefaults.standard.set(false, forKey: "Refresh")
                                        }
                                        
                                        DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(3), execute: {
                                            self.navigationController?.popViewController(animated: true)
                                        })
                                        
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
                else{
                    let alert = UIAlertController(title: "Sub-User", message: "Please select any one group to acces this user", preferredStyle: UIAlertController.Style.alert)
                    alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
            }
        }
    }
    
    func getControllerList()
    {
        if shareUserId==0
        {
            btn_Delete.isEnabled = false
            SKLoader.sharedInstance.show()
            ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/controller/list", params:nil, method: .GET, success:
            { (data, response, error) in
                do
                {
                    if(response?.statusCode==200)
                    {
                        let jsonObject = try JSONSerialization.jsonObject(with: data!)
                        if let json = jsonObject as? [String: Any]
                        {
                            DispatchQueue.main.async
                            { [self] in
                                arrCntrlList = (json["controllerList"] as? NSArray)!
                                SKLoader.sharedInstance.hide()
                                checked = Array(repeating: false, count: arrCntrlList.count)
                                tableview.reloadData()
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
        else
        {
            btn_Delete.isEnabled = true
            SKLoader.sharedInstance.show()
            ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/shareuser/\(SubUsrCode)/details", params:nil, method: .GET, success:
            { (data, response, error) in
                do
                {
                    if(response?.statusCode==200)
                    {
                        let jsonObject = try JSONSerialization.jsonObject(with: data!)
                        if let json = jsonObject as? [String: Any]
                        {
                            DispatchQueue.main.async
                            { [self] in
                                
                                let jsonVal = (json["data"] as? AnyObject)!
                                arrCntrlList = (jsonVal["controllerList"] as? NSArray)!
                                
                                let shareUserDetails = (jsonVal["shareUserDetails"] as? AnyObject)!
                                subUserId = ((shareUserDetails as AnyObject).value(forKey: "subuserId") as! Int)
                                
                                for object in arrCntrlList
                                {
                                    let shareFlag = ((object as AnyObject).value(forKey: "shareFlag") as? Int ?? 0)
                                    checked.append((shareFlag != 0))
                                }
                                
                                SKLoader.sharedInstance.hide()
                                //checked = Array(repeating: false, count: arrCntrlList.count)
                                tableview.reloadData()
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
    }
    
    // MARK: - UITableView delegate and data source methods
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return arrCntrlList.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
       return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        
        if checked[indexPath.row] == false{
            cell.accessoryType = .none
        } else if checked[indexPath.row] {
            cell.accessoryType = .checkmark
        }
        
        cell.textLabel?.text = (arrCntrlList[indexPath.row] as AnyObject).value(forKey: "deviceName") as? String
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)

        if let cell = tableView.cellForRow(at: indexPath as IndexPath) {
            if cell.accessoryType == .checkmark {
                cell.accessoryType = .none
                checked[indexPath.row] = false
            } else {
                cell.accessoryType = .checkmark
                checked[indexPath.row] = true
            }
        }
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
