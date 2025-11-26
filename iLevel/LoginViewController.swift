//
//  LoginViewController.swift
//  iLevel
//
//  Created by MAC Air on 31/03/22.
//

import UIKit
import Foundation
import var CommonCrypto.CC_MD5_DIGEST_LENGTH
import func CommonCrypto.CC_MD5
import typealias CommonCrypto.CC_LONG
import CryptoKit
 
 class LoginViewController: UIViewController, UITextFieldDelegate {

    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var ilogoView: UIImageView!
    @IBOutlet weak var loginView: UIView!
    @IBOutlet weak var txtf_phoneNumber: UITextField!
    @IBOutlet weak var txtf_password: UITextField!
    
    @IBOutlet weak var lbl_forgotPw: UILabel!
    @IBOutlet weak var lbl_signUp: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()

        loginView.layer.cornerRadius = 15
        loginView.clipsToBounds = true
        loginView.layer.masksToBounds = false
        loginView.layer.shadowRadius = 7
        loginView.layer.shadowOpacity = 0.6
        loginView.layer.shadowOffset = CGSize(width: 0, height: 5)
        loginView.layer.shadowColor = UIColor.red.cgColor
        
        loginView.center = CGPoint(x: view.frame.size.width  / 2, y: view.frame.size.height/2-44)
        ilogoView.center = CGPoint(x: view.frame.size.width  / 2, y: (view.frame.size.height/2) - 280)
        
        txtf_password.delegate = self
        
        
        let tapFPw = UITapGestureRecognizer(target: self, action: #selector(LoginViewController.tapFunctionFPw))
        lbl_forgotPw.isUserInteractionEnabled = true
        lbl_forgotPw.addGestureRecognizer(tapFPw)
        
        let tapSiUp = UITapGestureRecognizer(target: self, action: #selector(LoginViewController.tapFunctionSinUp))
        lbl_signUp.isUserInteractionEnabled = true
        lbl_signUp.addGestureRecognizer(tapSiUp)
        
    }
    
    @objc
    func tapFunctionFPw(sender:UITapGestureRecognizer) {
        let loginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "ForgotPwViewControllerSID") as! ForgotPwViewController
        self.navigationController?.pushViewController(loginVC, animated: true)
    }
    
    @objc
    func tapFunctionSinUp(sender:UITapGestureRecognizer) {
        let signupVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SignUpViewControllerSID") as! SignUpViewController
        self.navigationController?.pushViewController(signupVC, animated: true)
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        self.navigationController?.setNavigationBarHidden(false, animated:true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    
    @IBAction func actionlogin(_ sender: Any)
    {
        if(txtf_phoneNumber.text == "")
        {
//        txtf_phoneNumber.text = "9994409123"
//        txtf_password.text = "123456"
        }
        if (validatePhoneNumber(value: ""+txtf_phoneNumber.text!))
        {
            print("Validate EmailID")
        }
        else
        {
            print("invalide EmailID")
        }
        
 
        if((txtf_phoneNumber.text!.count>0) && (txtf_password.text!.count>0))
        {
            checkLoginDetail()
        }
        else
        {
            let alert = UIAlertController(title: "Login", message: "Please enter your Mobile number and Passwod...", preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
        
    }
    
    func validatePhoneNumber(value: String) -> Bool
    {
        print(value)
        let PHONE_REGEX = "^((\\+)|(00))[0-9]{6,14}$";
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", PHONE_REGEX)
        let result =  phoneTest.evaluate(with: value)
        return result
    }
    
    func MD5(string: String) -> Data
    {
            let length = Int(CC_MD5_DIGEST_LENGTH)
            let messageData = string.data(using:.utf8)!
            var digestData = Data(count: length)

            _ = digestData.withUnsafeMutableBytes { digestBytes -> UInt8 in
                messageData.withUnsafeBytes { messageBytes -> UInt8 in
                    if let messageBytesBaseAddress = messageBytes.baseAddress, let digestBytesBlindMemory = digestBytes.bindMemory(to: UInt8.self).baseAddress {
                        let messageLength = CC_LONG(messageData.count)
                        CC_MD5(messageBytesBaseAddress, messageLength, digestBytesBlindMemory)
                    }
                    return 0
                }
            }
        
            return digestData
    }
    
    func checkLoginDetail()
    {
        if Reachability.isConnectedToNetwork()
        {
            SKLoader.sharedInstance.show()
            
            let md5String = MD5(string:txtf_password.text!)
            let md5Hex =  md5String.map { String(format: "%02hhx", $0) }.joined()
            print("md5Hex: \(md5Hex)")

            //let md5Base64 = md5String.base64EncodedString()
            //print("md5Base64: \(md5Base64)")
            
            let deviceID = UIDevice.current.identifierForVendor!.uuidString
            let devicetoken = UserDefaults.standard.value(forKey: "token") as? String

               
            let Url = String(format: "http://3.1.62.165:8080/api/v1/signin")
            guard let serviceUrl = URL(string: Url) else { return }
            let parameters = ["mobileCountryCode": "+91", "mobileNumber": txtf_phoneNumber.text ?? NSNull(), "password" : md5Hex, "deviceToken" : devicetoken ?? deviceID, "language":"1", "appId": 3] as Dictionary<String, Any>
                print(parameters)
                var request = URLRequest(url: serviceUrl)
                request.httpMethod = "POST"
                request.setValue("Application/json", forHTTPHeaderField: "Content-Type")
                guard let httpBody = try? JSONSerialization.data(withJSONObject: parameters, options: []) else {
                    return
                }
                request.httpBody = httpBody
                request.timeoutInterval = 20
                let session = URLSession.shared
                session.dataTask(with: request) { [self] (data, response, error) in
                    
                    if let data = data
                    {
                        do
                        {
                            let jsonWithObjectRoot = try JSONSerialization.jsonObject(with: data, options: [])
                            
                            if let json = jsonWithObjectRoot as? [String: Any]
                            {
                                print("json",json)
                                let res_code = json["code"] as? Int64
                                if(res_code==200)
                                {
                                    DispatchQueue.main.async
                                    { [self] in
                                        SKLoader.sharedInstance.hide()
                                        let data = json["data"] as? NSDictionary
                                        let regDetails = data!.object(forKey:"regDetails") as? NSDictionary
                                        
                                        UserDefaults.standard.set((regDetails as AnyObject).value(forKey: "userId") as? NSNumber, forKey: "UserID")
                                        
                                        let MQTTIP = data!.object(forKey:"mqttIPAddress") as? String ?? "3.0.229.165"

                                        var cmstr = MQTTIP.components(separatedBy: "//")
                                        var cmstr2 = cmstr[1].components(separatedBy: ":")
                                        var MQTTIP2 = cmstr2[0] ?? "3.0.229.165"
                                          
                                        let MQTTpass = data!.object(forKey: "mqttPassword") as! String
                                          
                                        let MQTTuser = data!.object(forKey: "mqttUserName") as! String
                                          
                                        UserDefaults.standard.set(MQTTIP2, forKey: "MQTTIP")

                                        UserDefaults.standard.set(MQTTpass, forKey: "MQTTPAS")

                                        UserDefaults.standard.set(MQTTuser, forKey: "MQTTUSR")
 
                                        UserDefaults.standard.set((regDetails as AnyObject).value(forKey: "userName"), forKey: "UserName")
                                        
                                        UserDefaults.standard.set(self.txtf_password.text!, forKey: "Password")
                                        
                                        UserDefaults.standard.set((regDetails as AnyObject).value(forKey: "mobileNumber"), forKey: "mobileNumber")
                                        
                                        UserDefaults.standard.set(true, forKey: "FromLogin")
                                        
                                        NotificationCenter.default.post(name: Notification.Name("setUserName"), object: nil)
                                        
                                        
                                        self.navigationController?.popViewController(animated: true)
                                    }
                                }
                                else
                                {
                                    DispatchQueue.main.async
                                    {
                                        SKLoader.sharedInstance.hide()
                                        self.showAlert(message: json["message"] as! String)
                                    }
                                }
                            }
                                
                        } catch {
                            print(error)
                        }
                    }
                }.resume()
        }
        else
        {
            let alert = UIAlertController(title: "No Internet Connection", message: "Make sure your device is connected to the internet.", preferredStyle: UIAlertController.Style.alert)
            alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
            self.present(alert, animated: true, completion: nil)
          
        }
    }
    
    func showAlert(message: String)
    {
        let alert = UIAlertController(title: "Login", message: "Your phone number or password is incorrect.. Please check and try again..", preferredStyle: UIAlertController.Style.alert)
        alert.addAction(UIAlertAction(title: "OK", style: UIAlertAction.Style.default, handler: nil))
        self.present(alert, animated: true, completion: nil)
    }
    
    
}
