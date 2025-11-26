//
//  ForgotPwViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/28/22.
//

import UIKit

class ForgotPwViewController: UIViewController, UITextFieldDelegate {
    
    @IBOutlet weak var phoneNumTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    @IBOutlet weak var conformPasswordTextField: UITextField!
    @IBOutlet weak var otpTextField: UITextField!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var sendOtpButton: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()

        //otpTextField.isHidden = true
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        self.navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
        return true
    }
    
    
    @IBAction func actionCancel(_ sender: Any)
    {
        navigationController?.popViewController(animated: true)
    }
    
    @IBAction func actionReset(_ sender: Any) {
        //registerService()
    }

    @IBAction func sendOTPButton(_ sender: Any) {
        //otpService()
    }
    

 

}
