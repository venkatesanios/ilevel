//
//  SignUpViewController.swift
//  iLevel
//
//  Created by mac Air New on 5/2/22.
//

import UIKit
import Foundation
import var CommonCrypto.CC_MD5_DIGEST_LENGTH
import func CommonCrypto.CC_MD5
import typealias CommonCrypto.CC_LONG
import CryptoKit

class SignUpViewController: UIViewController,UITextFieldDelegate {
    
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var btn_userType: UIButton!
    @IBOutlet weak var lblFlag: UITextField!
    @IBOutlet weak var lblCountryCode: UILabel!
    @IBOutlet weak var txtfUserName: UITextField!
    @IBOutlet weak var txtPhoneNumber: UITextField!
    @IBOutlet weak var txtfAddrOne: UITextField!
    @IBOutlet weak var txtfAddrTwo: UITextField!
    @IBOutlet weak var txtfVilladge: UITextField!
    @IBOutlet weak var txtfTown: UITextField!
    @IBOutlet weak var txtfCity: UITextField!
    @IBOutlet weak var txtfPostCode: UITextField!
    @IBOutlet weak var txtfEmailId: UITextField!
    @IBOutlet weak var txtfAltPhoNo: UITextField!
    @IBOutlet weak var txtfPw: UITextField!
    @IBOutlet weak var txtfCnPwd: UITextField!
    
    @IBOutlet weak var submitBtn: UIButton!
    @IBOutlet weak var cancelBtn: UIButton!
    @IBOutlet weak var pullDownButton: UIButton!
   
    var countriesViewController = CountriesViewController()
    var countryCode: String?
    
    var scrollOffset : CGFloat = 0
    var distance : CGFloat = 0
    var dtTile = ""

    // MARK: viewDidLoad --------------------------------------------------------------
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if #available(iOS 11.0, *)
        {
            self.scrollView.contentInsetAdjustmentBehavior = .never
        }else
        {
            self.automaticallyAdjustsScrollViewInsets = false
        }
        
        dtTile = "Customer"
        let optionsClosure = { [self] (action: UIAction) in
             print(action.title)
            dtTile = action.title
            showTextFld(cstType: action.title)
        }
        pullDownButton.menu = UIMenu(children: [
             UIAction(title: "Customer", state: .on, handler: optionsClosure),
             UIAction(title: "Delar", handler: optionsClosure),
             UIAction(title: "Admin", handler: optionsClosure),
           ])
        
        setupCountryPicker()
        showTextFld(cstType: "Customer")
        
    }
    
    // MARK: viewWillAppear -----------------------------------------------------------
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: true)
        
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillHide), name: UIResponder.keyboardWillHideNotification, object: nil)
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
    }
    
    
    // MARK: keyboard Will Show and Hide methods --------------------------------------
    @objc func keyboardWillShow(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {

            var safeArea = self.view.frame
            safeArea.size.height += scrollView.contentOffset.y
            safeArea.size.height -= keyboardSize.height + (UIScreen.main.bounds.height*0.04) // Adjust buffer to your liking

            // determine which UIView was selected and if it is covered by keyboard
            let activeField: UIView?
            
            if(dtTile.elementsEqual("Delar"))
            {
                activeField = [txtfAddrOne,txtfAddrTwo,txtfVilladge,txtfTown,txtfCity,txtfPostCode,txtfEmailId,txtfAltPhoNo,txtfPw,txtfCnPwd].first { $0.isFirstResponder }
            }
            else
            {
                activeField = [txtfCnPwd].first { $0.isFirstResponder }
            }
            
            if let activeField = activeField {
                if safeArea.contains(CGPoint(x: 0, y: activeField.frame.maxY)) {
                    print("No need to Scroll")
                    return
                } else {
                    distance = activeField.frame.maxY - safeArea.size.height
                    scrollOffset = scrollView.contentOffset.y
                    self.scrollView.setContentOffset(CGPoint(x: 0, y: scrollOffset + distance), animated: true)
                }
            }
            // prevent scrolling while typing
            scrollView.isScrollEnabled = false
        }
    }
    @objc func keyboardWillHide(notification: NSNotification) {
            if distance == 0 {
                return
            }
            // return to origin scrollOffset
            self.scrollView.setContentOffset(CGPoint(x: 0, y: scrollOffset), animated: true)
            scrollOffset = 0
            distance = 0
            scrollView.isScrollEnabled = true
    }
    
    
    // MARK: UITextField methods ---------------------------------------------------
    
    func showTextFld(cstType:String)
    {
        if (cstType.elementsEqual("Delar"))
        {
            scrollView.contentSize = CGSize(width: view.frame.size.width, height: 1100)
            txtfAddrOne.isHidden = false
            txtfAddrTwo.isHidden = false
            txtfVilladge.isHidden = false
            txtfTown.isHidden = false
            txtfCity.isHidden = false
            txtfPostCode.isHidden = false
            txtfEmailId.isHidden = false
            txtfAltPhoNo.isHidden = false
            
            txtfAddrOne.frame = CGRect(x: 18, y: 402, width: view.frame.size.width-34, height: 45)
            txtfAddrTwo.frame = CGRect(x: 18, y: 462, width: view.frame.size.width-34, height: 45)
            txtfVilladge.frame = CGRect(x: 18, y: 522, width: view.frame.size.width-34, height: 45)
            txtfTown.frame = CGRect(x: 18, y: 582, width: view.frame.size.width-34, height: 45)
            txtfCity.frame = CGRect(x: 18, y: 644, width: view.frame.size.width-34, height: 45)
            txtfPostCode.frame = CGRect(x: 18, y: 704, width: view.frame.size.width-34, height: 45)
            txtfEmailId.frame = CGRect(x: 18, y: 764, width: view.frame.size.width-34, height: 45)
            txtfAltPhoNo.frame = CGRect(x: 18, y: 824, width: view.frame.size.width-34, height: 45)
            txtfPw.frame = CGRect(x: 18, y: 884, width: view.frame.size.width-34, height: 45)
            txtfCnPwd.frame = CGRect(x: 18, y: 944, width: view.frame.size.width-34, height: 45)
            
            cancelBtn.frame = CGRect(x: 18, y: 1004, width: 111, height: 45)
            submitBtn.frame = CGRect(x: view.frame.size.width-206, y: 1004, width: 190, height: 45)
        }
        else{
            scrollView.contentSize = CGSize(width: view.frame.size.width, height: scrollView.frame.size.height)
            txtfAddrOne.isHidden = true
            txtfAddrTwo.isHidden = true
            txtfVilladge.isHidden = true
            txtfTown.isHidden = true
            txtfCity.isHidden = true
            txtfPostCode.isHidden = true
            txtfEmailId.isHidden = true
            txtfAltPhoNo.isHidden = true
            txtfPw.frame = CGRect(x: 18, y: 402, width: view.frame.size.width-34, height: 45)
            txtfCnPwd.frame = CGRect(x: 18, y: 462, width: view.frame.size.width-34, height: 45)
            
            cancelBtn.frame = CGRect(x: 18, y: 522, width: 111, height: 45)
            submitBtn.frame = CGRect(x: view.frame.size.width-206, y: 522, width: 190, height: 45)
        }
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        if (dtTile.elementsEqual("Delar"))
        {
            if textField == txtfUserName {
                txtfAddrOne.becomeFirstResponder()
            } else if textField == txtfAddrOne {
                txtfAddrTwo.becomeFirstResponder()
            } else if textField == txtfAddrTwo {
                txtfVilladge.becomeFirstResponder()
            } else if textField == txtfVilladge {
                txtfTown.becomeFirstResponder()
            }else if textField == txtfTown {
                txtfCity.becomeFirstResponder()
            }else if textField == txtfCity {
                txtfPostCode.becomeFirstResponder()
            }else if textField == txtfPostCode {
                txtfEmailId.becomeFirstResponder()
            }else if textField == txtfEmailId {
                txtfAltPhoNo.becomeFirstResponder()
            }else if textField == txtfAltPhoNo {
                txtfPw.becomeFirstResponder()
            }else if textField == txtfPw {
                txtfCnPwd.becomeFirstResponder()
            }else {
                dismissKeyBord()
            }
        }
        else{
            
            if textField == txtfUserName {
                txtfPw.becomeFirstResponder()
            } else if textField == txtfPw {
                txtfCnPwd.becomeFirstResponder()
            }
            else{
                dismissKeyBord()
            }
        }
        
        return true
    }
    
    @objc func dismissKeyBord(){
        self.view.endEditing(true)
        if self.view.frame.origin.y != 0 {
            self.view.frame.origin.y = 0
        }
    }
    
    
    // MARK: CountryPicker methods ---------------------------------------------------
    
    func setupCountryPicker(){
        self.countriesViewController = CountriesViewController()
        self.countriesViewController.delegate = self
        self.countriesViewController.allowMultipleSelection = false
        if let info = self.getCountryAndName() {
            countryCode = info.countryCode!
            self.lblFlag.text = info.countryFlag!
            self.lblCountryCode.text = info.countryCode!
        }
    }
    
    private func getCountryAndName(_ countryParam: String? = nil) -> CountryModel? {
        if let path = Bundle.main.path(forResource: "CountryCodes", ofType: "json") {
            do {
                let data = try Data(contentsOf: URL(fileURLWithPath: path), options: .mappedIfSafe)
                let jsonObj = JSON(data)
                let countryData = CountryListModel.init(jsonObj.arrayValue)
                let locale: Locale = Locale.current
                var countryCode: String?
                if countryParam != nil {
                    countryCode = countryParam
                } else {
                    countryCode = locale.regionCode
                }
                let currentInfo = countryData.country?.filter({ (cm) -> Bool in
                    return cm.countryShortName?.lowercased() == countryCode?.lowercased()
                })
                
                if currentInfo!.count > 0 {
                    return currentInfo?.first
                } else {
                    return nil
                }
                
            } catch {
                // handle error
            }
        }
        return nil
    }
    
    @IBAction func btnCountryPicker(_ sender: UIButton) {
        DispatchQueue.main.async {
            CountriesViewController.show(countriesViewController: self.countriesViewController, toVar: self)
        }
    }
    
    // MARK: Validation methods ---------------------------------------------------
    func isValidPhone(phone: String) -> Bool {
        let phoneRegex = "^[0-9+]{0,1}+[0-9]{9}$"
        let phoneTest = NSPredicate(format: "SELF MATCHES %@", phoneRegex)
        return phoneTest.evaluate(with: phone)
    }
    
    //Method is used to show alert
    func showAlertMessage(_ message : String){
        let alert = UIAlertController(title: "", message: message, preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .cancel, handler: nil)
        alert.addAction(ok)
        self.present(alert, animated: true, completion: nil)
    }
    
    // MARK: button actions method ---------------------------------------------------
    @IBAction func Cancel()
    {
        self.scrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func btnCreateAccount(_ sender: Any)
    {
        //self.scrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
        if (dtTile.elementsEqual("Delar"))
        {
            if (txtPhoneNumber.text!.count > 0 && txtfUserName.text!.count > 0 && txtfAddrOne.text!.count > 0 && txtfAddrTwo.text!.count > 0 && txtfVilladge.text!.count > 0 && txtfTown.text!.count > 0 && txtfCity.text!.count > 0 && txtfPostCode.text!.count > 0 && txtfEmailId.text!.count > 0 && txtfAltPhoNo.text!.count > 0 && txtfPw.text!.count > 0 && txtfCnPwd.text!.count > 0)
            {
                registerUser()
            }
            else
            {
                //empty
                showAlertMessage("All are Mandatory fields, Please fill and try again...")
                return
            }
        }
        else
        {
            if (txtPhoneNumber.text!.count > 0 && txtfUserName.text!.count > 0 && txtfPw.text!.count > 0 && txtfCnPwd.text!.count > 0)
            {
                if (!(txtfPw.text!.elementsEqual(txtfCnPwd.text!)))
                {
                    showAlertMessage("Password and confirm password is missmatched..")
                    return
                }
                else
                {
                    registerUser()
                }
            }
            else
            {
                //empty
                showAlertMessage("All are Mandatory fields, Please fill and try again...")
                return
            }
        }
    }
    
    func registerUser()
    {
        var cCode = lblCountryCode.text
        cCode!.removeFirst()
        
        let md5String = MD5(string:txtfPw.text!)
        let md5Hex =  md5String.map { String(format: "%02hhx", $0) }.joined()
        
        let md5Hex1 =  md5String.map { String(format: "%02.2hhx", $0) }.joined()
        let devToken = md5Hex1
        
        let uuid = UIDevice.current.identifierForVendor?.uuidString
        
        SKLoader.sharedInstance.show()
        var paramsDictionary = [String:Any]()
        if (dtTile.elementsEqual("Delar"))
        {
            paramsDictionary["mobileCountryCode"] = "\(cCode ?? "91")"
            paramsDictionary["mobileNumber"] = "\(txtPhoneNumber.text!)"
            paramsDictionary["userName"] = "\(txtfUserName.text!)"
            paramsDictionary["userType"] = 2
            paramsDictionary["language"] = 1
            paramsDictionary["addressOne"] = "\(txtfAddrOne.text!)"
            paramsDictionary["addressTwo"] = "\(txtfAddrTwo.text!)"
            paramsDictionary["village"] = "\(txtfVilladge.text!)"
            paramsDictionary["town"] = "\(txtfTown.text!)"
            paramsDictionary["city"] = "\(txtfCity.text!)"
            paramsDictionary["state"] = "\(txtfUserName.text!)"//state
            paramsDictionary["postalCode"] = "\(txtfPostCode.text!)"
            paramsDictionary["email"] = "\(txtfEmailId.text!)"
            paramsDictionary["password"] = "\(md5Hex)"
            paramsDictionary["deviceToken"] = "\(devToken)"
            paramsDictionary["macAddress"] = "\(uuid ?? "0")"
            
            var jsonArray: [[String: Any]] = [[String: Any]]()
            let json = (["mobileNumber": "\(txtfAltPhoNo.text!)"] as [String : Any])
            jsonArray.append(json)
            paramsDictionary["altPhoneNum"] = jsonArray
        }
        else
        {
            paramsDictionary["mobileCountryCode"] = "\(cCode ?? "91")"
            paramsDictionary["mobileNumber"] = "\(txtPhoneNumber.text!)"
            paramsDictionary["userName"] = "\(txtfUserName.text!)"
            paramsDictionary["userType"] = 1
            paramsDictionary["language"] = 1
            paramsDictionary["addressOne"] = ""
            paramsDictionary["addressTwo"] = ""
            paramsDictionary["village"] = ""
            paramsDictionary["town"] = ")"
            paramsDictionary["city"] = ""
            paramsDictionary["state"] = ""//state
            paramsDictionary["postalCode"] = ""
            paramsDictionary["email"] = ""
            paramsDictionary["password"] = "\(md5Hex)"
            paramsDictionary["deviceToken"] = "\(devToken)"
            paramsDictionary["macAddress"] = "\(uuid ?? "0")"
            
            var jsonArray: [[String: Any]] = [[String: Any]]()
            let json = (["mobileNumber": ""] as [String : Any])
            jsonArray.append(json)
            paramsDictionary["altPhoneNum"] = jsonArray
        }
        

        ClientService.sharedInstance.makeAPICall(url: "user", params:paramsDictionary, method: .POST, success:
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
                            
                            DispatchQueue.main.asyncAfter(deadline: .now() + .seconds(2), execute: {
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
}


//Countrycode delegate methods
extension SignUpViewController: CountriesViewControllerDelegate {
    func countriesViewController(_ countriesViewController: CountriesViewController, didSelectCountries countries: [Country]) {
        
        countries.forEach { co in
            //Logger.println(co.name)
        }
    }
    
    func countriesViewControllerDidCancel(_ countriesViewController: CountriesViewController) {
        
        //Logger.println("user hass been tap cancel")
    }
    
    func countriesViewController(_ countriesViewController: CountriesViewController, didSelectCountry country: Country) {
        if let info = self.getCountryAndName(country.countryCode) {
            countryCode = info.countryCode!
            self.lblFlag.text = info.countryFlag!
            self.lblCountryCode.text = info.countryCode!
        }
    }
    
    func countriesViewController(_ countriesViewController: CountriesViewController, didUnselectCountry country: Country) {
        //Logger.println(country.name + " unselected")
    }
}
