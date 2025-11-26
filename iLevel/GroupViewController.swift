//
//  GroupViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/13/22.
//

import UIKit

class GroupViewController: UIViewController, UITableViewDelegate, UITableViewDataSource
{
    @IBOutlet weak var tableview: UITableView!
    var arrGName = NSMutableArray()
    var arrGID = NSMutableArray()
    var flagStatus = 0
    var editGroup = Bool()
    
    override func viewDidLoad() {
        super.viewDidLoad()

        editGroup = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) { [self] in
            SKLoader.sharedInstance.show()
            getGroupList()
        }
    }
    
    func getGroupList()
    {
        arrGName.removeAllObjects()
        arrGID.removeAllObjects()

        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster", params:nil, method: .GET, success:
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
                            let data = (json["data"] as? NSArray)!
                            for object in data as! Array<Any>
                            {
                                let groupName = ((object as AnyObject).value(forKey: "groupName") as? String ?? "nil")
                                let groupId = ((object as AnyObject).value(forKey: "userGroupId") as? Int32 ?? 0)
                                arrGName.add(groupName)
                                arrGID.add(groupId)
                            }
                            tableview.reloadData()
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
    
    @IBAction func addNewGroup(_ sender:UIBarButtonItem!)
    {
        flagStatus = 1
        alertWithTextField(title: "Add New Group", message: nil, placeholder: "Add your group name") { [self] result in
            addGroup(groupName: result)
        }
    }
    
    @IBAction func cancelAction(_ sender:UIBarButtonItem!)
    {
        self.dismiss(animated: true, completion: nil)
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return arrGName.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath)
        cell.textLabel?.text = (arrGName[indexPath.row] as! String)
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration?
    {
        let edit = UIContextualAction(style: .normal, title: "Edit") { [self] (_, view, _) in
            print("edit")
            flagStatus = 0
            alertWithTextField(title: "Edit Group", message: nil, placeholder: (arrGName[indexPath.row] as! String)) { [self] result in
                updateGroup(groupId: Int((self.arrGID[indexPath.row] as! Int32)), groupName: result)
            }
        }
        edit.backgroundColor = .blue
        //edit.backgroundColor = UIColor(patternImage: UIImage(named: "pencilEditWideFrame")!)
        
        let delete = UIContextualAction(style: .normal, title: "Delete") { [self] (_, view, _) in
            let alert = UIAlertController(title: "Delete group", message: "Are you sure! you want to delete the " + (arrGName[indexPath.row] as! String)+" group?", preferredStyle: .alert)
                
            let ok = UIAlertAction(title: "Yes", style: .default, handler: { [self] action in
                     deleteGroup(groupId: Int((self.arrGID[indexPath.row] as! Int32)))
                 })
                 alert.addAction(ok)
                 let cancel = UIAlertAction(title: "No", style: .default, handler: { action in
                 })
                 alert.addAction(cancel)
                 DispatchQueue.main.async(execute: {
                    self.present(alert, animated: true)
            })
        }
        delete.backgroundColor = .red
        
        return UISwipeActionsConfiguration(actions: [delete, edit])

    }
    
    public func alertWithTextField(title: String? = nil, message: String? = nil, placeholder: String? = nil, completion: @escaping ((String) -> Void) = { _ in }) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField() { newTextField in
            if(self.flagStatus == 0)
            {
                newTextField.placeholder = placeholder
                newTextField.text = placeholder
            }
            else
            {
                newTextField.placeholder = placeholder
            }
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion("") })
        alert.addAction(UIAlertAction(title: "Submit", style: .default) { action in
            if
                let textFields = alert.textFields,
                let tf = textFields.first,
                let result = tf.text
            { completion(result) }
            else
            { completion("") }
        })
        present(alert, animated: true)
    }
    
    func deleteGroup(groupId: Int)
    {
        var paramsDictionary = [String:Any]()
        paramsDictionary["groupId"] = groupId

        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster/\(groupId)", params:paramsDictionary, method: .DELETE, success:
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
                            getGroupList()
                            editGroup = true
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
    
    func addGroup(groupName: String)
    {
        var paramsDictionary = [String:Any]()
        paramsDictionary["groupName"] = groupName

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
                            getGroupList()
                            editGroup = true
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
    
    func updateGroup(groupId: Int, groupName: String)
    {
        var paramsDictionary = [String:Any]()
        paramsDictionary["groupId"] = groupId
        paramsDictionary["groupName"] = groupName

        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster", params:paramsDictionary, method: .PUT, success:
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
                            getGroupList()
                            editGroup = true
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

extension UIViewController
{
    func showToast(message : String, seconds: Double)
    {
        let alert = UIAlertController(title: nil, message: message, preferredStyle: .alert)
        alert.view.backgroundColor = .black
        alert.view.alpha = 0.5
        alert.view.layer.cornerRadius = 15
        self.present(alert, animated: true)
        DispatchQueue.main.asyncAfter(deadline: DispatchTime.now() + seconds) {
            alert.dismiss(animated: true)
        }
    }
}
