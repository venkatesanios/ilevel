//
//  ViewController.swift
//  CustomSideMenuiOSExample
//
//  Created by niagara automation
//

import UIKit
import Foundation


class HomeViewController: UIViewController, UIScrollViewDelegate, UITableViewDelegate,UITableViewDataSource
{
    @IBOutlet var sideMenuBtn: UIBarButtonItem!
    
    @IBOutlet weak var tableview: UITableView!
    
    @IBOutlet weak var scrollViewTitle: UIScrollView!
    @IBOutlet weak var segment: UISegmentedControl!
    @IBOutlet weak var lbl_btryVolt: UILabel!
    @IBOutlet weak var lbl_solVolt: UILabel!
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var pageControll: UIPageControl!
    @IBOutlet weak var view_bottom: UIView!
    @IBOutlet weak var btn_left: UIButton!
    @IBOutlet weak var btn_rignt: UIButton!
    @IBOutlet weak var view_bv: UIView!
    @IBOutlet weak var view_sv: UIView!
    @IBOutlet weak var lbl_grpTitle: UILabel!
    @IBOutlet weak var lblUnitName: UILabel!
    @IBOutlet weak var lblLastSyncDate: UILabel!
    
    @IBOutlet weak var sharedevice_btn: UIBarButtonItem!
    @IBOutlet weak var view_UnitTile: UIView!

    var shared_flag = false
    var frame = CGRect.zero
    var safeFrame = CGRect.zero
    var resultsGroupDetails = NSArray()
     var pageNumber = 0
    var pageNumberOld = 0
    var flagDidload = 0
    var gastype = String()
    var marr_ModelID = NSMutableArray()
    var marr_ctrlLatestMsg = NSMutableArray()
    var marr_controllerID = NSMutableArray()
    var marr_deviceId = NSMutableArray()
    var marr_unitName = NSMutableArray()
    
    var contentOffset:CGFloat = 0.0
    var pageNumberTV = 0
    var pageCellHeight:CGFloat = 0.0
 
    override func viewDidLoad() {
        super.viewDidLoad()
        // Menu Button Tint Color
        self.scrollCall()
         
    }
   
     
     func scrollCall()
    {
        navigationController?.navigationBar.tintColor = .white
        sideMenuBtn.target = revealViewController()
        sideMenuBtn.action = #selector(revealViewController()?.revealSideMenu)
        
        let myNicelLogoWidth = 100
        let myNiceLogoHeight = 44
        let imageView = UIImageView(frame: CGRect(x: 0, y: 0, width: myNicelLogoWidth, height: myNiceLogoHeight))
        imageView.contentMode = .scaleAspectFit
        imageView.center = (navigationController?.navigationBar.center)!
        let image = UIImage(named: "inner_page_logo.png")
        imageView.image = image
        navigationItem.titleView = imageView
        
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
        
        NotificationCenter.default.addObserver(self, selector: #selector(functionLogin), name: Notification.Name("callLoginFuction"), object: nil)
        
        scrollView.delegate = self
        scrollViewTitle.frame =  CGRect(x: 0, y: safeFrame.minY+46, width: safeFrame.width, height: 34)
        view_bottom.frame =  CGRect(x: 0, y: safeFrame.height, width: safeFrame.width, height: 80)
        
        view_UnitTile.frame =  CGRect(x: 0, y: safeFrame.minY+81, width: safeFrame.width, height: 50)
        
        scrollView.frame =  CGRect(x: 2, y: view_UnitTile.frame.maxY+2, width: safeFrame.width-4, height: safeFrame.height-179)
        scrollView.addSubview(tableview)
        
        btn_left.frame =  CGRect(x: 10, y: 13, width: 50, height: 50)
        btn_rignt.frame =  CGRect(x: safeFrame.width-60, y: 13, width: 50, height: 50)
        view_bv.frame =  CGRect(x: 65, y: 13, width: (safeFrame.width/2)-65, height: 50)
        view_sv.frame =  CGRect(x: view_bv.frame.origin.x + (view_bv.frame.size.width+2), y: 13, width: (safeFrame.width/2)-65, height: 50)
        
        pageControll.frame =  CGRect(x: 5, y: view_bottom.frame.origin.x-26, width: safeFrame.width-10, height: 26)
        flagDidload = 1
        
        scrollView.bounces = false
        pageNumberTV = 0
        
       /* let barButtonMenu = UIMenu(title: "", children: [
                    UIDeferredMenuElement({ completion in
                        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                            let items = (1...10).map { UIAction(title: "Dynamic Menu Item \($0-1)", image:UIImage(systemName: "image")) { action in
                                print(action.title)
                                print("your index is: \(action)")
                            }}
                            completion([UIMenu(title: "", options: .displayInline, children: items)])
                        }
                    })
                ])
       
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "", image: UIImage(systemName: "filemenu.and.cursorarrow"), primaryAction: nil, menu: barButtonMenu)*/
        
        sharedevice_btn.tintColor = .lightGray
        MQTTServer.sharedInstanceMqtt.mqttSetting()
        MQTTServer.sharedInstanceMqtt.mqttConnect()
    }
    
   
    
    override func viewWillAppear(_ animated: Bool)
    {
        self.callinggroup()
    }
 
    func callinggroup()
    {
        if UserDefaults.standard.object(forKey: "UserID") != nil
        {
            if (flagDidload==1 || UserDefaults.standard.bool(forKey: "FromLogin")==true)
            {
                UserDefaults.standard.set(false, forKey: "FromLogin")
                flagDidload = 0
                resultsGroupDetails = NSArray()
                 segment.removeAllSegments()
                segment.insertSegment(withTitle: "item", at: segment.numberOfSegments, animated: true)
                segment.insertSegment(withTitle: "item1", at: segment.numberOfSegments, animated: true)
                
                scrollView.isHidden = true
                view_UnitTile.isHidden = true
                pageControll.isHidden = true
                view_bottom.isHidden = true
                scrollViewTitle.isHidden = true
                SKLoader.sharedInstance.show()
                if(shared_flag == true)
                {
                    print("callinggroup getUserGroupListshare")
                getUserGroupListshare()
                }
                else
                {
                    print("callinggroup getUserGroupList")
                getUserGroupList()
                }
            }
            else
            {
                print("callinggroup else")
                //no need to refresh home page
            }
        }
        else
        {
            let loginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LoginViewControllerSID") as! LoginViewController
            self.navigationController?.pushViewController(loginVC, animated: false)
        }
    }
    
    @IBAction func viewGrpAction(_ sender:UIBarButtonItem!)
    {
        let groupVC = storyboard!.instantiateViewController(withIdentifier: "GroupSID") as? GroupViewController
        present(groupVC!, animated: true, completion: nil)
    }
    
    @objc func functionLogin(notification: NSNotification)
    {
        NotificationCenter.default.removeObserver(self)
        NotificationCenter.default.addObserver(self, selector: #selector(functionLogin), name: Notification.Name("callLoginFuction"), object: nil)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.0)
        {
            let loginVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "LoginViewControllerSID") as! LoginViewController
            self.navigationController?.pushViewController(loginVC, animated: false)
        }
    }

    
    @IBAction func segmentedValueChanged(_ sender:UISegmentedControl!)
    {
        scrollView.scrollRectToVisible(CGRect(x: CGFloat(Int(scrollView.frame.size.width)*(sender.selectedSegmentIndex)), y: 0, width: scrollView.frame.size.width, height: scrollView.frame.size.height), animated: true)
        loadConternt(pageNumber: (sender.selectedSegmentIndex))
        pageNumber = sender.selectedSegmentIndex
        print("segmentedValueChanged",sender.selectedSegmentIndex)
    }
    @IBAction func Shared_Action(_ sender: Any) {
        print("shared_flag:",shared_flag)
        pageNumber = 0
        if(shared_flag == true)
        {
            shared_flag = false
            getUserGroupList()
            sharedevice_btn.tintColor = .black
         }
        else
        {
            shared_flag = true
         getUserGroupListshare()
            sharedevice_btn.tintColor = .white
        }
        self.callinggroup()
        print("shared_flag before:",shared_flag)
        
    }
    
    @IBAction func btn_Settingspagecall(_ sender: UIButton)
    {
       /*  let settingVC = self.storyboard?.instantiateViewController(withIdentifier: "OXTsettingTVControllerID") as! OXTsettingTVController
        settingVC.gastype = self.gastype
        print("self.gastype:",self.gastype)
        self.navigationController?.pushViewController(settingVC, animated: true)
       */
      print("sender.tag",sender.tag)
        let modelid = (marr_ModelID.object(at:sender.tag) as? Int ?? 33 )
             alertWithTextField(title: "Mesasge", message: "Please enter your password to access the Oxygen tank Settings", placeholder: "Enter your password"){ result in
                 let password = (UserDefaults.standard.string(forKey: "Password") ?? "")
                   if(result != nil)
                {
                      self.passwordget(model: modelid,Psw: result)
                 }
                else
                {
                    self.showToast(message: "Enter Correct Password!", seconds: 2.0)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
                        self.navigationController?.popViewController(animated: true)
                    })

                 }
            }
 
          
    }
    
    func passwordget(model:Int,Psw:String)
    {
        print("model",model,"Psw",Psw)
 
        var paramsDictionaryMain = [String:Any]()
        paramsDictionaryMain["modelId"] = model
        paramsDictionaryMain["password"] = Psw
        print("\n\nparamsDictionaryMain",paramsDictionaryMain)
        var theJSONText = ""
        if let theJSONData = try? JSONSerialization.data(
            withJSONObject: paramsDictionaryMain,
            options: []) {
            theJSONText = String(data: theJSONData,
                                 encoding: .ascii)!
        }
       // paramsDictionaryMain = paramsDictionaryMain
        print("\n\n\n paramsDictionaryMain",theJSONText)
           //http://3.1.62.165:8080/api/v1/password
        ClientService.sharedInstance.makeAPICall(url: "password", params: paramsDictionaryMain, method: .POST, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    print("jsonObject",jsonObject)
                    if let json = jsonObject as? [String: Any]
                    {
                        let code = json["code"] as? Int
                        let cmsg = json["message"] as? String
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.0)
                        {
                        if(code == 200)
                        {
                             
                              let settingVC = self.storyboard?.instantiateViewController(withIdentifier: "OXTsettingTVControllerID") as! OXTsettingTVController
                             settingVC.gastype = self.gastype
                             self.navigationController?.pushViewController(settingVC, animated: true)
 
                         SKLoader.sharedInstance.hide()
                            
                    }
                    
                    else
                    {
                        self.showToast(message: "Password is incorrect!", seconds: 2.0)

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
                SKLoader.sharedInstance.hide()
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
               print("JSONSerialization failure error:", response as Any)
               SKLoader.sharedInstance.hide()
        })
        
    }
     
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView)
    {
        if (scrollView==tableview)
        {
            print("tableview end scrolling")
        }
        else{
            pageNumber = Int(scrollView.contentOffset.x / scrollView.frame.size.width)
            pageControll.currentPage = Int(pageNumber)
            segment.selectedSegmentIndex = pageNumber
            loadConternt(pageNumber: pageNumber)
        }
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView)
    {
        NSLog("Table view scroll detected at offset: %f", scrollView.contentOffset.y)
    }
    
    func scrollViewDidEndDragging(_ scrollView: UIScrollView,
                            willDecelerate decelerate: Bool)
    {
        print("tableview.contentSize.height",tableview.contentSize.height,"marr_ctrlLatestMsg.count",marr_ctrlLatestMsg.count)
        if(tableview.contentSize.height > 1)
        {
        pageCellHeight = CGFloat(Int(tableview.contentSize.height)/marr_ctrlLatestMsg.count)
    }
        print("else:\(pageCellHeight)")
        if (scrollView==tableview)
        {
            if scrollView.contentOffset.y > contentOffset {
                pageNumberTV += 1
                tableview.setContentOffset(CGPoint(x: 0, y: pageNumberTV * Int(pageCellHeight)), animated: true)
            }
            else if scrollView.contentOffset.y < contentOffset {
                pageNumberTV -= 1
                tableview.setContentOffset(CGPoint(x: 0, y: pageNumberTV * Int(pageCellHeight)), animated: true)
            }
      
            contentOffset = CGFloat(pageNumberTV * Int(pageCellHeight))
            
            lblUnitName.text = (marr_unitName.object(at: pageNumberTV) as! String)
            let clrMsg = marr_ctrlLatestMsg.object(at: pageNumberTV)
            let result = (clrMsg as! String).split(separator: ":")
            
            lbl_btryVolt.text = String(result[15])
            lbl_solVolt.text = String(result[17])
            
            let dateFormatterGet = DateFormatter()
            dateFormatterGet.dateFormat = "dd/MM/yyyy HH;mm;ss"

            let dateFormatterPrint = DateFormatter()
            dateFormatterPrint.dateFormat = "MMM d, yyyy - h:mm a"

            let date: Date? = dateFormatterGet.date(from: ""+String(result[21])+" "+String(result[23]))
            
            self.lblLastSyncDate.text = "Last update - " + dateFormatterPrint.string(from: date!)
            
            let deviceId = marr_deviceId.object(at: pageNumberTV)
            let cntID = marr_controllerID.object(at: pageNumberTV)
            UserDefaults.standard.set(deviceId, forKey: "DeviceId")
            UserDefaults.standard.set(cntID as! NSNumber, forKey: "ControllerID")
            UserDefaults.standard.set(lblUnitName.text, forKey: "UnitName")
            
            print("page:\(pageNumberTV)")
        }
        else
        {
            
        }
        
    }
    
    func loadConternt(pageNumber: Int)
    {
        if pageNumberOld != pageNumber
        {
            if(shared_flag == true)
            {
                pageNumberOld = pageNumber
                segment.selectedSegmentIndex = pageNumber
                let userGroupId = ((resultsGroupDetails[Int(pageNumber)] as AnyObject).value(forKey: "shareUserId") as AnyObject)
                let groupName = ((resultsGroupDetails[Int(pageNumber)] as AnyObject).value(forKey: "groupName") as AnyObject)
                SKLoader.sharedInstance.show()
                
                getControllerDetailsshare(index: Int(pageNumber), shareid: userGroupId as! Int, groupName: groupName as! String)
                
              
            }
            else
            {
            pageNumberOld = pageNumber
            segment.selectedSegmentIndex = pageNumber
            let userGroupId = ((resultsGroupDetails[Int(pageNumber)] as AnyObject).value(forKey: "userGroupId") as? Int ?? 0)
            let groupName = ((resultsGroupDetails[Int(pageNumber)] as AnyObject).value(forKey: "groupName") as? String ?? "NA")
            SKLoader.sharedInstance.show()
            getControllerDetails(index: Int(pageNumber), cntID: userGroupId as! Int, groupName: groupName as! String)
            }
        }
        else{
            //this page already loaded
        }
        
    }
    
    func getUserGroupList()
    {
        ClientService.sharedInstance.makeAPICall(url: "controller/user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster", params:nil, method: .GET, success:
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
                            let res_code = json["code"] as? Int
                            if(res_code==200)
                            {
                                segment.removeAllSegments()
                                resultsGroupDetails = NSArray()
                                resultsGroupDetails = (json["data"] as? NSArray)!
                                print("\n\n\nList:",resultsGroupDetails)
                            var index = 0
                            for object in resultsGroupDetails as! Array<Any>
                            {
                                let groupName = ((object as AnyObject).value(forKey: "groupName") as? String ?? "nil")
                                print("groupName:",groupName)
                                if(index==0)
                                {
                                    lbl_grpTitle.text = groupName
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)

                                }
                                else if(index==1)
                                {
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)

                                }
                                else
                                {
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)
                                }
                                index = index + 1
                            }
                            
                            segment.selectedSegmentIndex = pageNumber
                            segment.apportionsSegmentWidthsByContent = true
                            
               
                            
                            SKLoader.sharedInstance.show()
                            createSpace(count: resultsGroupDetails.count)
                        }
                            else
                            {
                                resultsGroupDetails = NSArray()
                                //shared_flag = true
                                self.showToast(message: "There are no controller in our Account", seconds: 2.0)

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
    
    func getUserGroupListshare()
    {
        //http://3.1.62.165:8080/api/v1/user/4417/invitee/list
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/invitee/list", params:nil, method: .GET, success:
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
                            let res_code = json["code"] as? Int
                            if(res_code==200)
                            {
                               
                                segment.removeAllSegments()
                                 resultsGroupDetails = NSArray()
                                resultsGroupDetails = (json["data"] as? NSArray)!
                                print("\n\n\nListshare:",resultsGroupDetails)
                            var index = 0
                            for object in resultsGroupDetails as! Array<Any>
                            {
                                let groupName = ((object as AnyObject).value(forKey: "userName") as? String ?? "nil")
                                print(groupName)
                                if(index==0)
                                {
                                    lbl_grpTitle.text = groupName
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)

                                   // segment.setTitle(groupName, forSegmentAt: 0)
                                }
                                else if(index==1)
                                {
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)

                                    //segment.setTitle(groupName, forSegmentAt: 1)
                                }
                                else
                                {
                                    segment.insertSegment(withTitle: groupName, at: index, animated: true)
                                }
                                index = index + 1
                            }
                            
                            segment.selectedSegmentIndex = pageNumber
                            segment.apportionsSegmentWidthsByContent = true
                            
               
                            
                            SKLoader.sharedInstance.show()
                            createSpace(count: resultsGroupDetails.count)
                        }
                            else
                            {
                                resultsGroupDetails = NSArray()
                               // shared_flag = false
                                self.showToast(message: "There are no Shared device in our Account", seconds: 2.0)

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
    
    func createSpace(count: Int)
    {
        print("createSpace",count)
        if count==1
        {
            lbl_grpTitle.isHidden = false
            segment.isHidden = true
        }
        else{
            lbl_grpTitle.isHidden = true
            segment.isHidden = false
        }
        
        DispatchQueue.main.async
        {
            self.pageControll.numberOfPages = count
            self.scrollView.contentSize = CGSize(width: (self.scrollView.frame.size.width * CGFloat(count)), height: self.scrollView.frame.size.height)
            self.scrollView.delegate = self
            self.scrollView.setContentOffset(CGPoint(x: 0, y: 0), animated: true)
            
            self.segment.selectedSegmentIndex = 0
            let userGroupId = ((self.resultsGroupDetails[0] as AnyObject).value(forKey: "userGroupId") as? Int ?? 0)
            let groupName = ((self.resultsGroupDetails[0] as AnyObject).value(forKey: "groupName") as? String ?? "NA")
            if(self.shared_flag == true)
            {
                let shareUserId = ((self.resultsGroupDetails[Int(self.pageNumber)] as AnyObject).value(forKey: "shareUserId") as? Int ?? 0)
                self.getControllerDetailsshare(index: 0, shareid: shareUserId as! Int, groupName: groupName as! String)
             }
            else
            {
            self.getControllerDetails(index: 0, cntID: userGroupId as! Int, groupName: groupName as! String)
            }
            
        }
    }
    
    func getControllerDetails(index: Int, cntID: Int, groupName: String)
    {
        self.frame.origin.x = self.scrollView.frame.size.width * CGFloat(index)
        self.frame.size = self.scrollView.frame.size
        
        tableview.frame =  CGRect(x: self.frame.origin.x, y: 0, width: scrollView.frame.size.width, height: scrollView.frame.size.height)
        tableview.setContentOffset(.zero, animated: true)
        tableview.isHidden = true
        
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/cluster/\(cntID)/controller", params:nil, method: .GET, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    if let json = jsonObject as? [String: Any]
                    {
                        print(json)
                        DispatchQueue.main.async
                        { [self] in
                            
                            marr_ModelID.removeAllObjects()
                            marr_ctrlLatestMsg.removeAllObjects()
                            marr_controllerID.removeAllObjects()
                            marr_deviceId.removeAllObjects()
                            marr_unitName.removeAllObjects()
                            
                            contentOffset = 0.0
                            pageNumberTV = 0
                            pageCellHeight = 0.0
                            let res_code = json["code"] as? Int
                            let res_message = json["message"] as? String
                            if(res_code==200)
                            {
                            let data = json["data"] as? NSArray
                            for object in data as! Array<Any>
                            {
                                let model_Id = (object as AnyObject).value(forKey: "model_Id") as? NSNumber
                                
                                if(model_Id==33 || model_Id==37)
                                {
                                    let ilevelVal = ((object as AnyObject).value(forKey: "ctrlLatestMsg") as? String ?? "nil")
                                    
                                    let controllerID = ((object as AnyObject).value(forKey: "userDeviceId")) as! Int
                                    
                                    let deviceId = (object as AnyObject).value(forKey: "deviceId") as? String
                                    print("deviceId getctrldeteil top",deviceId)
                                    MQTTServer.sharedInstanceMqtt.subscribemqtt(imeino: deviceId!)

                                    
                                    let deviceName = ((object as AnyObject).value(forKey: "deviceName") as? String ?? "nil")
                                    
                                    marr_ModelID.add(model_Id as Any)
                                    marr_ctrlLatestMsg.add(ilevelVal)
                                    marr_controllerID.add(controllerID)
                                    marr_deviceId.add(deviceId as Any)
                                    marr_unitName.add(deviceName)
                                    
                                    tableview.isHidden = false
                                    tableview.reloadData()
                                    scrollView.isHidden = false
                                    view_UnitTile.isHidden = false
                                    pageControll.isHidden = false
                                    view_bottom.isHidden = false
                                    scrollViewTitle.isHidden = false
                                    SKLoader.sharedInstance.hide()
                                 
                                }
                                else
                                {
                                    //niagara smart drip values
                                    print("NO values")
                                    scrollView.isHidden = false
                                    view_UnitTile.isHidden = false
                                    pageControll.isHidden = false
                                    view_bottom.isHidden = false
                                    scrollViewTitle.isHidden = false
                                    
                                    SKLoader.sharedInstance.hide()
                                }
                            }
                            
                            if(marr_deviceId.count >  0)
                            {
                            lblUnitName.text = (marr_unitName.object(at: pageNumberTV) as! String)
                            let clrMsg = marr_ctrlLatestMsg.object(at: pageNumberTV)
                            let result = (clrMsg as! String).split(separator: ":")
                            
                            lbl_btryVolt.text = String(result[15])
                            lbl_solVolt.text = String(result[17])
                            
                            let dateFormatterGet = DateFormatter()
                            dateFormatterGet.dateFormat = "dd/MM/yyyy HH;mm;ss"

                            let dateFormatterPrint = DateFormatter()
                            dateFormatterPrint.dateFormat = "MMM d, yyyy - h:mm a"

                            let date: Date? = dateFormatterGet.date(from: ""+String(result[21])+" "+String(result[23]))
                            
                            self.lblLastSyncDate.text = "Last update - " + dateFormatterPrint.string(from: date!)
                            
                            let deviceId = marr_deviceId.object(at: pageNumberTV)
                            let cntID = marr_controllerID.object(at: pageNumberTV)
                             //   print("deviceId getctrldeteil",deviceId)
                            UserDefaults.standard.set(deviceId, forKey: "DeviceId")
                                MQTTServer.sharedInstanceMqtt.subscribemqtt(imeino: deviceId as? String ?? "")
                            UserDefaults.standard.set(cntID as! NSNumber, forKey: "ControllerID")
                        }
                        }
                            else
                            {
                                self.showToast(message: res_message ?? "There are no controller in our Account", seconds: 2.0)

//                                marr_ModelID.removeAllObjects()
//                                marr_ctrlLatestMsg.removeAllObjects()
//                                marr_controllerID.removeAllObjects()
//                                marr_deviceId.removeAllObjects()
//                                marr_unitName.removeAllObjects()
//
//                                contentOffset = 0.0
//                                pageNumberTV = 0
//                                pageCellHeight = 0.0
//
//                                scrollView.isHidden = false
//                                view_UnitTile.isHidden = false
//                                pageControll.isHidden = false
//                                view_bottom.isHidden = false
//                                scrollViewTitle.isHidden = false
//
//                                SKLoader.sharedInstance.hide()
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
                SKLoader.sharedInstance.hide()
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
               print(error as Any)
               SKLoader.sharedInstance.hide()
        })
    }
    
    func getControllerDetailsshare(index: Int, shareid: Int, groupName: String)
    {
        self.frame.origin.x = self.scrollView.frame.size.width * CGFloat(index)
        self.frame.size = self.scrollView.frame.size
        
        tableview.frame =  CGRect(x: self.frame.origin.x, y: 0, width: scrollView.frame.size.width, height: scrollView.frame.size.height)
        tableview.setContentOffset(.zero, animated: true)
        tableview.isHidden = true
        //http://3.1.62.165:8080/api/v1/user/2558/share/572/controller
        ClientService.sharedInstance.makeAPICall(url: "user/\(UserDefaults.standard.integer(forKey: "UserID"))/share/\(shareid)/controller", params:nil, method: .GET, success:
        { (data, response, error) in
            do
            {
                if(response?.statusCode==200)
                {
                    let jsonObject = try JSONSerialization.jsonObject(with: data!)
                    if let json = jsonObject as? [String: Any]
                    {
                        print(json)
                        DispatchQueue.main.async
                        { [self] in
                            
                            marr_ModelID.removeAllObjects()
                            marr_ctrlLatestMsg.removeAllObjects()
                            marr_controllerID.removeAllObjects()
                            marr_deviceId.removeAllObjects()
                            marr_unitName.removeAllObjects()
                            
                            contentOffset = 0.0
                            pageNumberTV = 0
                            pageCellHeight = 0.0
                            let res_code = json["code"] as? Int
                            if(res_code==200)
                            {
                            let data = json["data"] as? NSArray
                            for object in data as! Array<Any>
                            {
                                let model_Id = (object as AnyObject).value(forKey: "model_Id") as? NSNumber
                                
                                if(model_Id==33 || model_Id==37)
                                {
                                    let ilevelVal = ((object as AnyObject).value(forKey: "ctrlLatestMsg") as? String ?? "nil")
                                    
                                    let controllerID = ((object as AnyObject).value(forKey: "userDeviceId")) as! Int
                                    
                                    let deviceId = (object as AnyObject).value(forKey: "deviceId") as? String
                                    MQTTServer.sharedInstanceMqtt.subscribemqtt(imeino: deviceId!)


                                    let deviceName = ((object as AnyObject).value(forKey: "deviceName") as? String ?? "nil")
                                    
                                    marr_ModelID.add(model_Id as Any)
                                    marr_ctrlLatestMsg.add(ilevelVal)
                                    marr_controllerID.add(controllerID)
                                    marr_deviceId.add(deviceId as Any)
                                    marr_unitName.add(deviceName)
                                    
                                    tableview.isHidden = false
                                    tableview.reloadData()
                                    scrollView.isHidden = false
                                    view_UnitTile.isHidden = false
                                    pageControll.isHidden = false
                                    view_bottom.isHidden = false
                                    scrollViewTitle.isHidden = false
                                    SKLoader.sharedInstance.hide()
                                 
                                }
                                else
                                {
                                    //niagara smart drip values
                                    print("NO values")
                                    scrollView.isHidden = false
                                    view_UnitTile.isHidden = false
                                    pageControll.isHidden = false
                                    view_bottom.isHidden = false
                                    scrollViewTitle.isHidden = false
                                    
                                    SKLoader.sharedInstance.hide()
                                }
                            }
                            
                            if(marr_deviceId.count >  0)
                            {
                            lblUnitName.text = (marr_unitName.object(at: pageNumberTV) as! String)
                            let clrMsg = marr_ctrlLatestMsg.object(at: pageNumberTV)
                            let result = (clrMsg as! String).split(separator: ":")
                            
                            lbl_btryVolt.text = String(result[15])
                            lbl_solVolt.text = String(result[17])
                            
                            let dateFormatterGet = DateFormatter()
                            dateFormatterGet.dateFormat = "dd/MM/yyyy HH;mm;ss"

                            let dateFormatterPrint = DateFormatter()
                            dateFormatterPrint.dateFormat = "MMM d, yyyy - h:mm a"

                            let date: Date? = dateFormatterGet.date(from: ""+String(result[21])+" "+String(result[23]))
                            
                            self.lblLastSyncDate.text = "Last update - " + dateFormatterPrint.string(from: date!)
                            
                            let deviceId = marr_deviceId.object(at: pageNumberTV)
                            let cntID = marr_controllerID.object(at: pageNumberTV)
                            UserDefaults.standard.set(deviceId, forKey: "DeviceId")
                            UserDefaults.standard.set(cntID as! NSNumber, forKey: "ControllerID")
 
                        }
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
                SKLoader.sharedInstance.hide()
            }
                
           },failure:{ (data, response, error) in
               // API call Failure
               print(error as Any)
               SKLoader.sharedInstance.hide()
        })
    }
    
    //Calucate percentage based on given values
    public func calculatePercentage(value:Double,percentageVal:Double)->Double{
        let val = value * percentageVal
        return val / 100.0
    }
    
    @objc func imageTapped(gesture: UIGestureRecognizer)
    {
        // if the tapped view is a UIImageView then set it to imageview
        if ((gesture.view as? UIImageView) != nil || (gesture.view) != nil)
        {
            if(shared_flag == true)
            {
                print("shared true")
                //Here you can initiate your new ViewController
                let graphVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "GraphViewControllerSID") as! GraphViewController
                let userId = UserDefaults.standard.integer(forKey: "UserID")
                let subUserId = ((self.resultsGroupDetails[pageNumber] as AnyObject).value(forKey: "userId") as? Int ?? 0 )

                print("resultsGroupDetails",resultsGroupDetails,"pageNumber",pageNumber,"subUserId",subUserId)
                graphVC.receivedGID = String(UserDefaults.standard.integer(forKey: "ControllerID"))
                graphVC.receivedUserID = userId
                graphVC.subUserId = subUserId
                self.navigationController?.pushViewController(graphVC, animated: true)
            }
            else{
                print("shared ")
                //Here you can initiate your new ViewController
                print("resultsGroupDetails",resultsGroupDetails,"pageNumber",pageNumber)
                let graphVC = UIStoryboard(name: "Main", bundle: nil).instantiateViewController(withIdentifier: "GraphViewControllerSID") as! GraphViewController
                let userId = ((self.resultsGroupDetails[pageNumber] as AnyObject).value(forKey: "userId") as? Int ?? 0 )
                let subUserId = ((self.resultsGroupDetails[pageNumber] as AnyObject).value(forKey: "subUserId") as? Int ?? 0 )

                print("resultsGroupDetails",resultsGroupDetails,"pageNumber",pageNumber)
                graphVC.receivedGID = String(UserDefaults.standard.integer(forKey: "ControllerID"))
                graphVC.receivedUserID = userId
                graphVC.subUserId = 0

                self.navigationController?.pushViewController(graphVC, animated: true)
            }
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int
    {
        return 1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        return marr_ctrlLatestMsg.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return scrollView.frame.size.height
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        let cell = tableView.dequeueReusableCell(withIdentifier: "Cell", for: indexPath) as! tableCellHome
        btn_rignt.tag = indexPath.row
        let clrMsg = marr_ctrlLatestMsg.object(at: indexPath.row)
        let result = (clrMsg as! String).split(separator: ":")
        
        let trimmedString = String(result[7]).trimmingCharacters(in: .whitespacesAndNewlines)
        gastype = trimmedString
        if(trimmedString.elementsEqual("1"))
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.537254902, green: 0.8901960784, blue: 0.8901960784, alpha: 1)
            cell.lblGasVal.text = "O₂"
        }
        else if(trimmedString.elementsEqual("2"))
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.231372549, green: 0.8117647059, blue: 0.4862745098, alpha: 1)
            cell.lblGasVal.text = "Ar"
         }
        else if(trimmedString.elementsEqual("3"))
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.8901960784, green: 0.9254901961, blue: 0.5647058824, alpha: 1)
            cell.lblGasVal.text = "CO₂"
        }
        else if(trimmedString.elementsEqual("4"))
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.6784313725, green: 0.5450980392, blue: 0.9176470588, alpha: 1)
            cell.lblGasVal.text = "N₂"
        }
        else if(trimmedString.elementsEqual("5"))
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.6784313725, green: 0.5450980392, blue: 0.9176470588, alpha: 1)
            cell.lblGasVal.text = "N₂O"
        }
        else
        {
            cell.vGasLevel.backgroundColor = #colorLiteral(red: 0.537254902, green: 0.8901960784, blue: 0.8901960784, alpha: 1)
            cell.lblGasVal.text = "O₂"
        }
        
        cell.lblPressureVal.text = String(result[5])
        cell.lblLevelVal.text = String(result[3])
        let klval = (result[9] as NSString).floatValue
        cell.lblKLVal.text = String(klval/1000)
        cell.lblCubicMeterVal.text = String(result[13])
        cell.lblTonVal.text = String(result[11])
        cell.lblGasPercentage.text = String(result[1]+" %")
        
        if(marr_ModelID.object(at: indexPath.row) as! Int==37)
        {
            let sv_hignt = cell.frame.size.height/5
            
            cell.imgvOXZtank.frame = CGRect(x: 0, y: 0, width: cell.frame.size.width, height: sv_hignt*2)
            cell.imgvOXZtank.image = UIImage(named: "tanker.png")
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(HomeViewController.imageTapped(gesture:)))
            cell.imgvOXZtank.addGestureRecognizer(tapGesture)
            cell.imgvOXZtank.isUserInteractionEnabled = true
            
            cell.vGasLevel.frame = CGRect(x: (cell.imgvOXZtank.bounds.size.width/3.4), y: (cell.imgvOXZtank.bounds.size.height) - (cell.imgvOXZtank.bounds.size.height/2.8), width: cell.imgvOXZtank.frame.size.width/1.50, height: 0)
          
            let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(HomeViewController.imageTapped(gesture:)))
            cell.vGasLevel.addGestureRecognizer(tapGesture1)
            cell.vGasLevel.clipsToBounds = true
            cell.vGasLevel.layer.cornerRadius = 31
            cell.vGasLevel.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
            
            let prtNo = Int(result[1])
            if(prtNo!>90){
                cell.vGasLevel.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
            }else{}
            
            cell.vGas.frame = CGRect(x: 10, y: sv_hignt*2+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
         
            cell.vPressure.frame = CGRect(x: 10, y: sv_hignt*3+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vLevel.frame = CGRect(x: 10, y: sv_hignt*4+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vKL.frame = CGRect(x: (cell.frame.width/2)+10, y: sv_hignt*2+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vCubicMeter.frame = CGRect(x: (cell.frame.width/2)+10, y: sv_hignt*3+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vTon.frame = CGRect(x: (cell.frame.width/2)+10, y: sv_hignt*4+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.lblGasPercentage.frame = CGRect(x: (cell.imgvOXZtank.frame.size.width/2)+22, y: (cell.imgvOXZtank.frame.size.height/2)-35, width: 70, height: 44)
            
            
            UIView.animate(withDuration: 3.0)
            { [self] in
                
                let floatVal  = (result[1] as NSString).floatValue
                let value = calculatePercentage(value: (cell.imgvOXZtank.bounds.size.height/2.0), percentageVal: Double(floatVal))
                
                cell.vGasLevel.frame = CGRect(x: (cell.imgvOXZtank.bounds.size.width/3.4), y: (cell.imgvOXZtank.bounds.size.height) - (cell.imgvOXZtank.bounds.size.height/2.8), width: cell.imgvOXZtank.frame.size.width/1.50, height: CGFloat(-value))
                
            }
        }
        else
        {
            let sv_hignt = cell.frame.size.height/6
            
            cell.imgvOXZtank.frame = CGRect(x: 0, y: 0, width: cell.frame.size.width/2, height: cell.frame.size.height)
            cell.imgvOXZtank.image = UIImage(named: "oxygen_tank.png")
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(HomeViewController.imageTapped(gesture:)))
            cell.imgvOXZtank.addGestureRecognizer(tapGesture)
            cell.imgvOXZtank.isUserInteractionEnabled = true
            
            cell.vGasLevel.frame = CGRect(x: (cell.imgvOXZtank.frame.origin.x + (cell.imgvOXZtank.bounds.size.width/6.5)), y: (cell.imgvOXZtank.bounds.size.height) - (cell.imgvOXZtank.bounds.size.height/6.8), width: cell.imgvOXZtank.frame.size.width/1.43, height: 0)
          
            let tapGesture1 = UITapGestureRecognizer(target: self, action: #selector(HomeViewController.imageTapped(gesture:)))
            cell.vGasLevel.addGestureRecognizer(tapGesture1)
            cell.vGasLevel.clipsToBounds = true
            cell.vGasLevel.layer.cornerRadius = 31
            cell.vGasLevel.layer.maskedCorners = [.layerMaxXMaxYCorner, .layerMinXMaxYCorner]
                
            let prtNo = Int(result[1])
            if(prtNo!>90){
                cell.vGasLevel.layer.maskedCorners = [.layerMaxXMinYCorner, .layerMinXMinYCorner]
            }else{}
            
            cell.vGas.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*0+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
         
            cell.vPressure.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*1+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vLevel.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*2+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vKL.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*3+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vCubicMeter.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*4+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.vTon.frame = CGRect(x: cell.imgvOXZtank.frame.size.width + 10, y: sv_hignt*5+5, width: (cell.frame.size.width/2)-20, height: sv_hignt-10)
            
            cell.lblGasPercentage.frame = CGRect(x: ((cell.imgvOXZtank.frame.size.width/2)-35), y: (cell.imgvOXZtank.frame.size.height/2)-22, width: 70, height: 44)
            
            UIView.animate(withDuration: 3.0)
            { [self] in
                
                let floatVal  = (result[1] as NSString).floatValue
                let value = calculatePercentage(value: (cell.imgvOXZtank.bounds.size.height) - (cell.imgvOXZtank.bounds.size.height/5.0), percentageVal: Double(floatVal))
                
                cell.vGasLevel.frame = CGRect(x: (cell.imgvOXZtank.frame.origin.x + (cell.imgvOXZtank.bounds.size.width/6.0)), y: (cell.imgvOXZtank.bounds.size.height) - (cell.imgvOXZtank.bounds.size.height/6.0), width: cell.imgvOXZtank.frame.size.width/1.45, height: CGFloat(-value))
                print(" cell.vGasLevel", cell.vGasLevel.frame)
                cell.vGasLevel.clipsToBounds = true
                cell.vGasLevel.layer.cornerRadius = 31
                
            }
        }
        
         
        return cell
    }

   
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {
        tableView.deselectRow(at: indexPath, animated: true)
    }
    public func alertWithTextField(title: String? = nil, message: String? = nil, placeholder: String? = nil, completion: @escaping ((String) -> Void) = { _ in }) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addTextField() { newTextField in
            newTextField.placeholder = placeholder
        }
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completion("")
        })
        alert.addAction(UIAlertAction(title: "Ok", style: .default) { action in
            if
                let textFields = alert.textFields,
                let tf = textFields.first,
                let result = tf.text
            { completion(result) }
            else
            { completion("") }
        })
        navigationController?.present(alert, animated: true)
    }
}


class tableCellHome : UITableViewCell
{
    @IBOutlet weak var imgvOXZtank: UIImageView!
    @IBOutlet weak var lblGasPercentage: UILabel!
    
    @IBOutlet weak var vGas: UIView!
    @IBOutlet weak var lblGasVal: UILabel!
    @IBOutlet weak var vPressure: UIView!
    @IBOutlet weak var lblPressureVal: UILabel!
    @IBOutlet weak var vLevel: UIView!
    @IBOutlet weak var lblLevelVal: UILabel!
    @IBOutlet weak var vKL: UIView!
    @IBOutlet weak var lblKLVal: UILabel!
    @IBOutlet weak var vCubicMeter: UIView!
    @IBOutlet weak var lblCubicMeterVal: UILabel!
    @IBOutlet weak var vTon: UIView!
    @IBOutlet weak var lblTonVal: UILabel!
    
    @IBOutlet weak var vGasLevel: UIView!
    
}


