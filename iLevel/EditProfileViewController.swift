//
//  EditProfileViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/13/22.
//

import UIKit

class EditProfileViewController: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var btnCancel: UIButton!
    @IBOutlet weak var btnSubmit: UIButton!
    
    @IBOutlet weak var btndeleteAcc: UIButton!
    @IBOutlet weak var tvMobileNo: UITextField!
    @IBOutlet weak var tvUsrName: UITextField!
    
    @IBOutlet weak var pullDownButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

                
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
            getUserDetails()
        }
        // btndeleteAcc.addTarget(self, action: #selector(deleteaction(sender:)), for: .touchUpInside)

    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    @IBAction func Cancel()
    {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func Submit()
    {
       /* Edit User
        GET
        http://3.1.62.165:8080/api/v1/user/1445

        PUT

        http://3.1.62.165:8080/api/v1/user
        {"mobileCountryCode":"91","mobileNumber":"8883855525","userName":"Santhosa","userType":1,"language":1,"addressOne":"","addressTwo":"","town":"","village":"","country":"","state":"","city":"","postalCode":"","altPhoneNum":[],"email":"","deviceToken":"dZ7zfcPRw48:APA91bFW0qDU9Y5037kCoBSKpZufm-GXWI2ba0GdLILAwuzVt3c1HZScJ93XH4lDtsJsJKlQBDi_MgM19zM7XMjxqFmXyv0oxqlA53yC6pCcjiUkMHOmXXNDNiNkrQZl4KmqBfrWXqtw","macAddress":"ee1dafd6134e9187","userId":1445}*/
    }
    
    func getUserDetails()
    {
        SKLoader.sharedInstance.show()
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))", params:nil, method: .GET, success:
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
                            let data = json["data"] as? NSDictionary
                            let regDetails = data!.object(forKey:"regDetails") as? NSDictionary
                            
                            tvUsrName.text = ((regDetails as AnyObject).value(forKey: "userName") as! String)
                            tvMobileNo.text = ((regDetails as AnyObject).value(forKey: "mobileNumber") as! String)
                            
                            setUserType(type: ((regDetails as AnyObject).value(forKey: "userType") as! String))
                            
                            SKLoader.sharedInstance.hide()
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
    
    func setUserType(type:String)
    {
        let optionsClosure = { (action: UIAction) in
             print(action.title)
        }
        
        if(type.elementsEqual("1"))
        {
            //customer
            pullDownButton.menu = UIMenu(children: [
                 UIAction(title: "Customer", state: .on, handler: optionsClosure),
                 UIAction(title: "Delar", handler: optionsClosure),
                 UIAction(title: "Admin", handler: optionsClosure),
               ])
        }
        else if(type.elementsEqual("2"))
        {
            //dealer
            pullDownButton.menu = UIMenu(children: [
                 UIAction(title: "Customer", handler: optionsClosure),
                 UIAction(title: "Delar", state: .on, handler: optionsClosure),
                 UIAction(title: "Admin", handler: optionsClosure),
               ])
        }
        else
        {
            //admin
            pullDownButton.menu = UIMenu(children: [
                 UIAction(title: "Customer", handler: optionsClosure),
                 UIAction(title: "Delar", handler: optionsClosure),
                 UIAction(title: "Admin", state: .on, handler: optionsClosure),
               ])
        }
    }
    
    func restRequestED()
    {
        var paramsDictionary = [String:Any]()
        paramsDictionary["groupName"] = "groupName"

        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster", params:paramsDictionary, method: .POST, success:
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
  

    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    @objc func  deleteaction(sender: UIButton)
    {
        let LogoutVC = storyboard!.instantiateViewController(withIdentifier: "deleteSID") as? DeleteAccViewController
        present(LogoutVC!, animated: true, completion: nil)
        
 
        
         
        
     }
    
    func delete()
    {
                var urlStr : String
                urlStr = String(format: "http://3.1.62.165:8080/api/v1/user/\(UserDefaults.standard.integer(forKey: "UserID"))")
                 let url = URL(string: urlStr)
                 var request = URLRequest(url: url!)
                 request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                request.setValue("web", forHTTPHeaderField: "deviceType")
                request.httpMethod = "PUT"
                let task = URLSession.shared.dataTask(with: request as URLRequest, completionHandler:
                {
                    data, response, error in
                    
                    if let jsonError = error
                    {
                        
                        DispatchQueue.main.async
                        {
                            let alertcontrolserver = UIAlertController(title : "Server Interupted", message : "Could not connect to the server", preferredStyle: .alert)
                            let okbtn1 = UIAlertAction(title: "ok", style: .default, handler: nil)
                            alertcontrolserver.addAction(okbtn1)
                            self.present(alertcontrolserver, animated: true, completion: nil)
                        }
                        
                    }
                    if let httpStatus = response as? HTTPURLResponse, httpStatus.statusCode == 200
                    {
                        do
                        {
                            let jsonData = data
                            let jsonResult = try (JSONSerialization.jsonObject(with: jsonData!, options: .mutableContainers) as? NSDictionary)!
                            let jsonmessage = (jsonResult.value(forKey: "message") as? String)!
                            let code = (jsonResult.value(forKey: "code") as? Int)!
                            if (code == 200)
                            {
                                DispatchQueue.main.sync
                                {
                                    let alertcontrol = UIAlertController(title : "Success", message : "Your Account & your details is deleted...", preferredStyle: .alert)
                                    let okbtn = UIAlertAction(title: "OK", style: .default, handler: { action in   self.okAction()
                                    })
                                    alertcontrol.addAction(okbtn)
                                    self.present(alertcontrol,animated : true,completion: nil)
                               }
                            }
                            else
                            {
                                DispatchQueue.main.sync
                                {
                                    let alertcontrol = UIAlertController(title : nil, message : jsonmessage, preferredStyle: .alert)
                                    let okbtn = UIAlertAction(title: "OK", style: .default, handler: nil)
                                    alertcontrol.addAction(okbtn)
                                    self.present(alertcontrol,animated : true,completion: nil)
                                }
                            }
                        }
                        catch let error
                        {
                            print(error.localizedDescription)
                        }
                    }
                    else
                    {
                        DispatchQueue.main.async
                        {
                            let alertcontrol = UIAlertController(title : nil, message : "Server Interrupted", preferredStyle: .alert)
                            let okbtn = UIAlertAction(title: "OK", style: .default, handler: nil)
                            alertcontrol.addAction(okbtn)
                            self.present(alertcontrol,animated : true,completion: nil)
                        }
                    }
                })
                
                task.resume()
            
    
        }
    func okAction()
    {
        UserDefaults.standard.set(nil, forKey: "UserID")
        NotificationCenter.default.post(name: Notification.Name("callLoginFuction"), object: nil)
        let LogoutVC = storyboard!.instantiateViewController(withIdentifier: "LogoutSID") as? LogoutViewController
        present(LogoutVC!, animated: true, completion: nil)
    }
    
    
    
    
 
 }
