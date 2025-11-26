//
//  ControllerTableViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/14/22.
//

import UIKit

class ControllerTableViewController: UITableViewController, UIActionSheetDelegate, UITextFieldDelegate {
    
    var controllerDetails = NSDictionary()
    @IBOutlet var txtfGName: UITextField!
    @IBOutlet var txtfMNumber: UITextField!
    @IBOutlet var lblCntyCode: UILabel!
    @IBOutlet var btnDrapDown: UIButton!
    
    @IBOutlet weak var txtemail5: UITextField!
    @IBOutlet weak var txtemail4: UITextField!
    @IBOutlet weak var txtemail3: UITextField!
    @IBOutlet weak var txtemail2: UITextField!
    @IBOutlet weak var txtemail1: UITextField!
    
    @IBOutlet var sw4G: UISwitch!
    @IBOutlet var sw2r3G: UISwitch!
    
    var resultsGD = NSArray()
    var slGrpName = "0"
    var slGrpID = 0
    
    var arrDrpDMenu = NSMutableArray()
    var arrCourseName : [String] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.navigationController?.navigationBar.tintColor = UIColor.black
        
        /*if #available(iOS 11.0, *) {
         self.tableView.contentInsetAdjustmentBehavior = .never
         } else {
         automaticallyAdjustsScrollViewInsets = false
         }*/
        
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "Cell")
        tableView.tableHeaderView = nil;
        sw4G.isOn = false
        sw2r3G.isOn = false
        getContrlInfo()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        controllerDetails = NSDictionary()
        txtfGName.text = ""
        txtfMNumber.text = ""
        txtemail1.text = ""
        txtemail2.text = ""
        txtemail3.text = ""
        txtemail4.text = ""
        txtemail5.text = ""
        resultsGD = NSArray()
        slGrpName = "0"
        slGrpID = 0
        arrDrpDMenu = NSMutableArray()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func cancelAction(_ sender:UIButton)
    {
        self.navigationController?.popViewController(animated: true)
    }
    
    @IBAction func switchStateDidChange4g(_ sender:UISwitch)
    {
        if (sender.isOn == true)
        {
            let alert = UIAlertController(title: "Internet Mode", message: "Are you sure! you want to ON the 4G internet?", preferredStyle: .alert)
            
            let ok = UIAlertAction(title: "Yes", style: .default, handler: { [self] action in
                sw2r3G.isOn = false
                internetOpration(operationMode: "10", sentSms: "IOTON")
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "No", style: .default, handler: { [self] action in
                sw4G.isOn = false
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
        else
        {
            let alert = UIAlertController(title: "Internet Mode", message: "Are you sure! you want to OFF the 4G internet?", preferredStyle: .alert)
            
            let ok = UIAlertAction(title: "Yes", style: .default, handler: { [self] action in
                sw2r3G.isOn = true
                internetOpration(operationMode: "9", sentSms: "INTERNETON")
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "No", style: .default, handler: { [self] action in
                sw4G.isOn = true
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
    }
    
    @IBAction func switchStateDidChange2g(_ sender:UISwitch)
    {
        if (sender.isOn == true)
        {
            let alert = UIAlertController(title: "Internet Mode", message: "Are you sure! you want to ON the 2G or 3G internet?", preferredStyle: .alert)
            
            let ok = UIAlertAction(title: "Yes", style: .default, handler: { [self] action in
                sw4G.isOn = false
                internetOpration(operationMode: "9", sentSms: "INTERNETON")
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "No", style: .default, handler: { [self] action in
                sw2r3G.isOn = false
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
        else
        {
            let alert = UIAlertController(title: "Internet Mode", message: "Are you sure! you want to OFF the 2G or 3G internet?", preferredStyle: .alert)
            
            let ok = UIAlertAction(title: "Yes", style: .default, handler: { [self] action in
                sw4G.isOn = true
                internetOpration(operationMode: "10", sentSms: "IOTON")
            })
            alert.addAction(ok)
            let cancel = UIAlertAction(title: "No", style: .default, handler: { [self] action in
                sw2r3G.isOn = true
            })
            alert.addAction(cancel)
            DispatchQueue.main.async(execute: {
                self.present(alert, animated: true)
            })
        }
    }
    
    
    
    @IBAction func actionSubmit(_ sender:UIButton)
    {
        SKLoader.sharedInstance.show()
        var intStatus = "0"
        if(sw4G.isOn == true)
        {
            intStatus = "10"
        }
        else
        {
            intStatus = "9"
        }
        var paramsDictionary = [String:Any]()
        paramsDictionary["userId"] = (UserDefaults.standard.integer(forKey: "UserID"))
        paramsDictionary["userDeviceId"] = (UserDefaults.standard.integer(forKey: "ControllerID"))
        paramsDictionary["countryCode"] = (controllerDetails.object(forKey: "customerCountryCode") as! String)
        paramsDictionary["simNumber"] = txtfMNumber.text
        paramsDictionary["deviceName"] = txtfGName.text
        print("email Address \(txtemail1.text ?? "" ),\(txtemail2.text ?? ""),\(txtemail3.text ?? ""),\(txtemail4.text ?? ""),\(txtemail1.text ?? ""),")
        paramsDictionary["emailAddress"] = "\(txtemail1.text ?? "" ),\(txtemail2.text ?? ""),\(txtemail3.text ?? ""),\(txtemail4.text ?? ""),\(txtemail1.text ?? ""),"
        paramsDictionary["groupId"] = slGrpID
        paramsDictionary["operationMode"] = intStatus
        paramsDictionary["editType"] = "0"
        paramsDictionary["gprsMode"] = "6"
        paramsDictionary["appSmsMode"] = "7"
        paramsDictionary["sentSms"] = ""
        
        
        ClientService.sharedInstance.makeAPICall(url: "controller", params:paramsDictionary, method: .PUT, success:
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
                            self.navigationController?.popViewController(animated: true)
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
    
    func internetOpration(operationMode: String, sentSms: String)
    {
        var paramsDictionary = [String:Any]()
        paramsDictionary["operationMode"] = operationMode
        paramsDictionary["sentSms"] = sentSms
        
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/subuser/0/controller/\(UserDefaults.standard.integer(forKey: "ControllerID"))/mode", params:paramsDictionary, method: .PUT, success:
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
    
    func getContrlInfo()
    {
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/subuser/0/controller/\(UserDefaults.standard.integer(forKey: "ControllerID"))/view", params:nil, method: .GET, success:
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
                            let data = (json["data"] as? AnyObject)!
                            controllerDetails = (data["controllerDetails"] as? AnyObject)! as! NSDictionary
                            slGrpName = (controllerDetails.object(forKey: "groupName") as! String)
                            slGrpID = (controllerDetails.object(forKey: "groupId") as! Int)
                            
                            btnDrapDown.setTitle(slGrpName, for: .normal)
                            
                            if((controllerDetails.object(forKey: "operationMode") as! String).elementsEqual("10"))
                            {
                                sw4G.isOn = true
                                sw2r3G.isOn = false
                            }
                            else{
                                sw4G.isOn = false
                                sw2r3G.isOn = true
                            }
                            resultsGD = (data["groupDetails"] as? NSArray)!
                            self.tableView.reloadData()
                            
                            setGroup()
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
    
    func setGroup()
    {
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0)
        { [self] in
            arrCourseName = []
            for object in resultsGD as! Array<Any>
            {
                let groupName = ((object as AnyObject).value(forKey: "groupName") as? String ?? "nil")
                arrCourseName.append(groupName)
            }
        }
    }
    
    @IBAction func ClickAction(_ sender: Any)
    {
        let actionSheetAlertController: UIAlertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        for title in arrCourseName {
            let action = UIAlertAction(title: title, style: .default) { [self] (action) in
                let index = arrCourseName.firstIndex(where: {$0 == title})
                slGrpID = ((self.resultsGD[index!] as AnyObject).value(forKey: "userGroupId") as AnyObject) as! Int
                self.btnDrapDown.setTitle(title, for: .normal)
            }
            action.setValue(CATextLayerAlignmentMode.left, forKey: "titleTextAlignment")
            actionSheetAlertController.addAction(action)
        }
        let cancelActionButton = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        actionSheetAlertController.addAction(cancelActionButton)
        self.present(actionSheetAlertController, animated: true, completion: nil)
    }
    
    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int
    {
        return super.numberOfSections(in: tableView)
    }
    
    override func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    
    override func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 0.0
    }
    
    override func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        return UIView()
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return super.tableView(tableView, numberOfRowsInSection: section)
    }
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        return super.tableView(tableView, cellForRowAt: indexPath)
    }
    
    override func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath)
    {
        if(controllerDetails.count>0)
        {
            if(indexPath.row==1)
            {
                cell.textLabel?.text = (controllerDetails.object(forKey: "deviceId") as! String)
            }
            else if(indexPath.row==9)
            {
                cell.textLabel?.text = (controllerDetails.object(forKey: "dateOfManufacture") as! String)
            }
            
            else if (indexPath.row==11)
            {
                cell.textLabel?.text = (controllerDetails.object(forKey: "serviceDealerName") as! String)
                cell.detailTextLabel?.text = "+" + (controllerDetails.object(forKey: "dealerCountryCode") as! String) + " " + (controllerDetails.object(forKey: "serviceDealerMobileNumber") as! String)
            }
            else if (indexPath.row==13)
            {
                var  emailString:String = (controllerDetails.object(forKey: "emailAddress") as! String)
                let emails = emailString.split(separator: ",", omittingEmptySubsequences: false).map { String($0) }
                
                txtemail1.text = emails.count > 0 ? emails[0] : ""
            }
            else if (indexPath.row==14)
            {
                var  emailString:String = (controllerDetails.object(forKey: "emailAddress") as! String)
                let emails = emailString.split(separator: ",", omittingEmptySubsequences: false).map { String($0) }
                
                txtemail2.text = emails.count > 1 ? emails[1] : ""
            }
            else if (indexPath.row==15)
            {
                var  emailString:String = (controllerDetails.object(forKey: "emailAddress") as! String)
                let emails = emailString.split(separator: ",", omittingEmptySubsequences: false).map { String($0) }
                
                txtemail3.text = emails.count > 2 ? emails[2] : ""
            }
     else if indexPath.row == 16 {
         var  emailString:String = (controllerDetails.object(forKey: "emailAddress") as! String)
                 let emails = emailString.split(separator: ",", omittingEmptySubsequences: false).map { String($0) }
                 
                 txtemail4.text = emails.count > 3 ? emails[3] : ""
    } else if (indexPath.row==17)
            {
        var  emailString:String = (controllerDetails.object(forKey: "emailAddress") as! String)
                let emails = emailString.split(separator: ",", omittingEmptySubsequences: false).map { String($0) }
                
                txtemail5.text = emails.count > 4 ? emails[4] : ""
            }
            else if (indexPath.row==19)
            {
                cell.textLabel?.text = (controllerDetails.object(forKey: "serviceDealerName") as! String)
                cell.detailTextLabel?.text = "+" + (controllerDetails.object(forKey: "dealerCountryCode") as! String) + " " + (controllerDetails.object(forKey: "serviceDealerMobileNumber") as! String)
            }
            else
            {
                lblCntyCode.text = "+" + (controllerDetails.object(forKey: "customerCountryCode") as! String)
                txtfMNumber.text = (controllerDetails.object(forKey: "simNumber") as! String)
                
                txtfGName.text = (controllerDetails.object(forKey: "deviceName") as! String)
            }
            
        }
        else
        {
            //no values in dic
        }
    }
    
    
    /*
     // Override to support conditional editing of the table view.
     override func tableView(_ tableView: UITableView, canEditRowAt indexPath: IndexPath) -> Bool {
     // Return false if you do not want the specified item to be editable.
     return true
     }
     */
    
    /*
     // Override to support editing the table view.
     override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
     if editingStyle == .delete {
     // Delete the row from the data source
     tableView.deleteRows(at: [indexPath], with: .fade)
     } else if editingStyle == .insert {
     // Create a new instance of the appropriate class, insert it into the array, and add a new row to the table view
     }
     }
     */
    
    /*
     // Override to support rearranging the table view.
     override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {
     
     }
     */
    
    /*
     // Override to support conditional rearranging of the table view.
     override func tableView(_ tableView: UITableView, canMoveRowAt indexPath: IndexPath) -> Bool {
     // Return false if you do not want the item to be re-orderable.
     return true
     }
     */
    
    /*
     // MARK: - Navigation
     
     // In a storyboard-based application, you will often want to do a little preparation before navigation
     override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
     // Get the new view controller using segue.destination.
     // Pass the selected object to the new view controller.
     }
     */
    
}
