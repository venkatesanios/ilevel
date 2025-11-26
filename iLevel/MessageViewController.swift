//
//  MessageViewController.swift
//  iLevel
//
//  Created by MAC Air on 29/03/22.
//

import UIKit

class MessageViewController: UIViewController, UITableViewDelegate,UITableViewDataSource{
    
    @IBOutlet weak var datepicker_btn: UIBarButtonItem!
    @IBOutlet weak var tableview: UITableView!
    @IBOutlet var imgvNR: UIImageView!
    var safeFrame = CGRect.zero
    var resultsMsg = NSMutableArray()
    var resultsDate = NSMutableArray()
    var resultsTime = NSMutableArray()
    
    let dateFormatterGet = DateFormatter()
    let dateFormatterPrint = DateFormatter()
    @IBOutlet weak var datePicker : UIDatePicker!
    var flag = 0
    var datestr = Date.getCurrentDate()
    @IBOutlet var msgBBItem: UIBarButtonItem!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        let deviceName = UIDevice().name
        print("deviceName:",deviceName)
        flag = 0
        msgBBItem.image = UIImage(systemName: "envelope")
        
        if #available(iOS 11.0, *)
        {
            let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene
            let window = windowScene?.windows.first
            safeFrame = window!.safeAreaLayoutGuide.layoutFrame
        }
        else
        {
            safeFrame = view.frame
        }
        
        tableview.frame =  CGRect(x: 0, y: safeFrame.minY+124, width: safeFrame.width, height: safeFrame.height)
        
        tableview.rowHeight = UITableView.automaticDimension
        tableview.estimatedRowHeight = UITableView.automaticDimension
        imgvNR.isHidden = true
      
//        datePicker.frame = CGRect(x: 0, y: 0, width: 150, height: 30)
        datePicker.maximumDate = Date()
        datePicker.datePickerMode = .date
       // datePicker.sizeToFit()
         datePicker.addTarget(self, action: #selector(datepickerchanged(_:)), for: .valueChanged)

       // datepicker_btn.addSubview(datePicker)
        
        getSMSData()
    }
    
    @IBAction func back()
    {
        navigationController?.popViewController(animated: true)
    }
    @objc func datepickerchanged(_ sender: Any) {
         dismiss(animated: true, completion: nil)
        print(datePicker.date)
        
         let dateFormatterGet = DateFormatter()
        dateFormatterGet.dateFormat = "MMM d, yyyy"

        let dateFormatterPrint = DateFormatter()
        dateFormatterPrint.dateFormat = "yyyy-MM-dd"
         datestr = dateFormatterPrint.string(from: datePicker.date)
        print("datestr:",datestr)
       getSMSData()
     }
 
    
    func getCurrentDate() -> String
    {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        return dateFormatter.string(from: Date())
    }
    
    @IBAction func clickMessage()
    {
        if flag==0 {
            flag=1
            msgBBItem.image = UIImage(systemName: "externaldrive.badge.timemachine")
            getSMSData()
        }
        else
        {
            flag=0
            msgBBItem.image = UIImage(systemName: "envelope")
            getSMSData()
        }
    }
    
    func getSMSData()
    {
        SKLoader.sharedInstance.show()
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/subuser/0/controller/\(UserDefaults.standard.integer(forKey: "ControllerID"))/report?fromDate='\(datestr)'&toDate='\(datestr)'&type=sendrevmsg", params:nil, method: .GET, success:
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
                                resultsMsg.removeAllObjects()
                                resultsDate.removeAllObjects()
                                resultsTime.removeAllObjects()
                                let result = (json["data"] as? NSArray)!
                                for object in result
                                {
                                    let ctrlMsg = ((object as AnyObject).value(forKey: "ctrlMsg") as? String ?? "nil")
                                    let date = ((object as AnyObject).value(forKey: "date") as? String ?? "nil")
                                    let time = ((object as AnyObject).value(forKey: "time") as? String ?? "nil")
                                    let result = ctrlMsg.split(separator: ":")
                                    
                                    if flag==0
                                    {
                                        if(!String(result[0]).contains("TNP"))
                                        {
                                            resultsMsg.add(ctrlMsg)
                                            resultsDate.add(date)
                                            resultsTime.add(time)
                                        }
                                        else{}
                                    }
                                    else{
                                        if(String(result[0]).contains("TNP"))
                                        {
                                            resultsMsg.add(ctrlMsg)
                                            resultsDate.add(date)
                                            resultsTime.add(time)
                                        }else{}
                                    }
                                }
                                self.tableview.reloadData()
                                SKLoader.sharedInstance.hide()
                               // self.imgvNR.isHidden = true
                            }
                        }
                        else{
                            //no record found
                            DispatchQueue.main.async
                            {
                                self.imgvNR.isHidden = false
                                SKLoader.sharedInstance.hide()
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
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return resultsMsg.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
       return UITableView.automaticDimension
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! tableCell
        DispatchQueue.main.async
        {
            cell.backView.layer.cornerRadius = 5
            cell.backView.layer.borderWidth = 0.5
            cell.backView.layer.borderColor = UIColor.lightGray.cgColor
            cell.backView.layer.masksToBounds = true
            cell.backView.layer.shadowColor = UIColor.gray.cgColor
            cell.backView.layer.shadowOffset = CGSize(width: 0, height: 2.0)
            cell.backView.layer.shadowRadius = 2.0
            cell.backView.layer.shadowOpacity = 1.0
            cell.backView.layer.masksToBounds = false
        }
        imgvNR.isHidden = true
        let sms = resultsMsg[indexPath.row]
        cell.lblMessage?.text = (sms as! String)
        
        dateFormatterGet.dateFormat = "dd/MM/yyyy HH:mm:ss"
        dateFormatterPrint.dateFormat = "MMM d, yyyy - h:mm a"

        let date = resultsDate[indexPath.row]
        let time = resultsTime[indexPath.row]
        
        let td = (date as! String) + " " + (time as! String)
        let f_date: Date? = dateFormatterGet.date(from: td)
        cell.lblDate?.text = dateFormatterPrint.string(from: f_date!)
        
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        tableView.deselectRow(at: indexPath, animated: true)
    }

}

class tableCell : UITableViewCell
{
    @IBOutlet weak var backView: UIView!
    @IBOutlet weak var lblMessage: UILabel!
    @IBOutlet weak var lblDate: UILabel!
}




