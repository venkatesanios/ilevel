//
//  DeleteAccViewController.swift
//  iLevel
//
//  Created by mac Air New on 8/30/22.
//

import UIKit

class DeleteAccViewController: UIViewController {
    @IBOutlet weak var btn_Cancel: UIButton!
    
    @IBOutlet weak var view_delete: UIView!
    @IBOutlet weak var btn_yes: UIButton!
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    
    @IBAction func deleteAction(_ sender: UIButton) {
       
        NotificationCenter.default.post(name: Notification.Name("callLoginFuction"), object: nil)
        self.delete()
    }
    
    @IBAction func Cancel_Action(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func delete()
    {
                var urlStr : String
                urlStr = String(format: "http://3.1.62.165:8080/api/v1/user/\(UserDefaults.standard.integer(forKey: "UserID"))")
                 let url = URL(string: urlStr)
                 print(url)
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
                            print("jsonResult",jsonResult)
                            let code = (jsonResult.value(forKey: "code") as? Int)!
                            if (code == 200)
                            {
                                DispatchQueue.main.sync
                                {
                                    let alertcontrol = UIAlertController(title : "Success", message : "Your Account & your details is deleted...", preferredStyle: .alert)
                                    let okbtn = UIAlertAction(title: "OK", style: .default, handler: nil)
                                    alertcontrol.addAction(okbtn)
                                    self.present(alertcontrol,animated : true,completion: nil)
                                    self.dismiss(animated: true, completion: nil)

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
}
