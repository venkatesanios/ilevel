//
//  LogoutViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/13/22.
//

import UIKit

class LogoutViewController: UIViewController {
    
    @IBOutlet weak var viewLogout: UIView!
    @IBOutlet weak var btnYes: UIButton!
    @IBOutlet weak var btnNo: UIButton!

    override func viewDidLoad() {
        super.viewDidLoad()
       
        viewLogout.center = view.center
        /*viewLogout.layer.shadowColor = UIColor.black.cgColor
        viewLogout.layer.shadowOpacity = 0.5
        viewLogout.layer.shadowOffset = CGSize(width: 3, height: 3)
        viewLogout.layer.shadowRadius = 05
        viewLogout.layer.shadowPath = UIBezierPath(rect: viewLogout.bounds).cgPath
        viewLogout.layer.shouldRasterize = true
        
        btnYes.layer.cornerRadius = 5.0
        btnYes.layer.borderColor = UIColor.gray.cgColor
        btnYes.layer.borderWidth = 0.5
        btnYes.clipsToBounds = true
        
        btnNo.layer.cornerRadius = 5.0
        btnNo.layer.borderColor = UIColor.gray.cgColor
        btnNo.layer.borderWidth = 0.5
        btnNo.clipsToBounds = true*/
        
    }
    
    @IBAction func back()
    {
        self.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func logout()
    {
        UserDefaults.standard.set(nil, forKey: "UserID")
        NotificationCenter.default.post(name: Notification.Name("callLoginFuction"), object: nil)
        self.dismiss(animated: true, completion: nil)
        MQTTServer.sharedInstanceMqtt.disconnect()
    }
}
