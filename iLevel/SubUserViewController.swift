//
//  SubUserViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/13/22.
//

import UIKit

class SubUserViewController: UIViewController, UITableViewDelegate, UITableViewDataSource{
    
    @IBOutlet var sideMenuBtn: UIBarButtonItem!
    @IBOutlet weak var tableview: UITableView!
    var arr_userList = NSArray()

    override func viewDidLoad() {
        super.viewDidLoad()

        navigationController?.navigationBar.tintColor = .white
        sideMenuBtn.target = revealViewController()
        sideMenuBtn.action = #selector(revealViewController()?.revealSideMenu)
        UserDefaults.standard.set(false, forKey: "Refresh")
        getSubUserList()
    }
    
    override func viewWillAppear(_ animated: Bool)
    {
        if UserDefaults.standard.bool(forKey: "Refresh")==true
        {
            getSubUserList()
            UserDefaults.standard.set(false, forKey: "Refresh")
        }else{
            //no refresh the page
        }
        
        tableview.delegate = self
        tableview.dataSource = self
        tableview.allowsSelection = true
        
        self.view.addGestureRecognizer(UITapGestureRecognizer(target: self.view, action: #selector(UIView.endEditing(_:))))
        
        if self.view.gestureRecognizers?.isEmpty == false{
            for recognizer in self.view.gestureRecognizers!{
                self.view.removeGestureRecognizer(recognizer)
            }
         }

    }
    
    func getSubUserList()
    {
        SKLoader.sharedInstance.show()
        
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/shareuser/list", params:nil, method: .GET, success:
            { [self] (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    if let json = jsonObject as? [String: Any]
                    {
                        DispatchQueue.main.async
                        { [self] in
                            let res_code = json["code"] as? Int
                            if(res_code==200)
                            {
                            let data = json["data"] as? NSDictionary
                            arr_userList = data!["subUserList"] as! NSArray
                            tableview.reloadData()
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
    
    
    // MARK: - UITableView delegate and data source methods
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return arr_userList.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "customCell", for: indexPath) as! tableCellSUr
        
        cell.lbl_subUserCode?.text = (arr_userList[indexPath.row] as AnyObject).value(forKey: "subUserCode") as? String
        cell.lbl_subUserCode?.textColor = .black
        cell.lbl_subUserName?.text = ""
        cell.lbl_subUserPhNo?.text = ""
        
        let userName = (arr_userList[indexPath.row] as AnyObject).value(forKey: "userName") as? String
        
        if(!userName!.elementsEqual(""))
        {
            cell.lbl_subUserName?.text = (arr_userList[indexPath.row] as AnyObject).value(forKey: "userName") as? String
            
            cell.lbl_subUserPhNo?.text = "+"+(((arr_userList[indexPath.row] as AnyObject).value(forKey: "mobileCountryCode") as! String) + " " + ((arr_userList[indexPath.row] as AnyObject).value(forKey: "mobileNumber") as! String))
        }
        else{
            //user details empty
        }
        cell.backgroundColor = .white
        return cell
    }
   

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        tableView.deselectRow(at: indexPath, animated: true)
        let suDetaiVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "SubUserDetailVCSID") as! SubUserDetailVC
        let userName = (arr_userList[indexPath.row] as AnyObject).value(forKey: "userName") as? String
        if(!userName!.elementsEqual(""))
        {
            suDetaiVC.shareUserId = ((arr_userList[indexPath.row] as AnyObject).value(forKey: "sharedUserId") as? Int)!
            suDetaiVC.SubUsrCode = ((arr_userList[indexPath.row] as AnyObject).value(forKey: "subUserCode") as? String)!
            suDetaiVC.UsrName = ((arr_userList[indexPath.row] as AnyObject).value(forKey: "userName") as? String)!
            suDetaiVC.UsrPhNumber = ((arr_userList[indexPath.row] as AnyObject).value(forKey: "mobileNumber") as? String)!
        }
        else{
            //user details empty
            suDetaiVC.shareUserId = 0
            suDetaiVC.SubUsrCode = ((arr_userList[indexPath.row] as AnyObject).value(forKey: "subUserCode") as? String)!
            suDetaiVC.UsrName = ""
            suDetaiVC.UsrPhNumber = ""
        }
        
        self.navigationController?.pushViewController(suDetaiVC, animated: true)
        
    }
    
    private func tableView(tableView: UITableView, willSelectRowAtIndexPath indexPath: NSIndexPath) -> NSIndexPath? {

        print([indexPath.row])

        return indexPath
    }

}

class tableCellSUr : UITableViewCell
{
    @IBOutlet weak var lbl_subUserCode: UILabel!
    @IBOutlet weak var lbl_subUserName: UILabel!
    @IBOutlet weak var lbl_subUserPhNo: UILabel!
    
}
