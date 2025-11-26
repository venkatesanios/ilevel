//
//  GraphViewController.swift
//  iLevel
//
//  Created by mac Air New on 4/7/22.
//

import UIKit
import PDFKit


class GraphViewController: UIViewController
{
    var frame = CGRect.zero
    var safeFrame = CGRect.zero
    
    var receivedGID: String = ""
    var receivedUserID: Int = 0
    let results : NSMutableArray = []
      var subUserId: Int = Int()
    
    let contentCellIdentifier = "ContentCellIdentifier"
    @IBOutlet weak var collectionView: UICollectionView!
    
    //for half cercle---------
    //@IBOutlet var gaugeView: GaugeView?
    @IBOutlet weak var containerView: UIView!
    @IBOutlet weak var lblPercent: UILabel!
    @IBOutlet weak var lblUName: UILabel!
    var flag = 0
    
    @IBOutlet weak var from_lbl: UILabel!
    @IBOutlet weak var to_lbl: UILabel!
    var gaugeView = GaugeView()
    var fromdatestr = Date.getCurrentDate()
    var datestr = Date.getCurrentDate()
    var timedatestr = ""
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var fromdatePicker: UIDatePicker!
    public var  path:URL!
    
    override func viewDidLoad() {
        super.viewDidLoad()
       
        self.navigationItem.title = "Send and Receive Data"
        let barButtonBack = UIBarButtonItem(image: UIImage(systemName: "arrow.left"), landscapeImagePhone: nil, style: .done, target: self, action: #selector(onBackButtonClicked))
        barButtonBack.tintColor = .black
        self.navigationItem.leftBarButtonItem = barButtonBack
         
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

        containerView.frame = CGRect(x: 0, y: safeFrame.minY+44, width: view.frame.size.width, height: 250.0)
        
        lblUName.frame = CGRect(x: 0, y: 125, width: containerView.frame.size.width, height: 30)
        lblPercent.frame = CGRect(x: 0, y: 160, width: containerView.frame.size.width, height: 30)
        
        fromdatePicker.maximumDate = Date()
        fromdatePicker.datePickerMode = .date
        fromdatePicker.addTarget(self, action: #selector(fromdatepickerchanged(_:)), for: .valueChanged)
 
         datePicker.maximumDate = Date()
         datePicker.datePickerMode = .date
         datePicker.addTarget(self, action: #selector(datepickerchanged(_:)), for: .valueChanged)

 
        collectionView.frame =  CGRect(x: 0, y: safeFrame.minY+44+250, width: safeFrame.width, height: safeFrame.height)
        
        collectionView.register(UINib(nibName: "ContentCollectionViewCell", bundle: nil),
                                forCellWithReuseIdentifier: contentCellIdentifier)
         
        getGrpDetails(userID: receivedUserID,subUserId: subUserId, contrID: receivedGID, fromDate: Date.getCurrentDate(), date: Date.getCurrentDate())
           
    }
     override func viewDidAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        view.addSubview(faButton)
        setupButton()
    }
     override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        faButton.removeFromSuperview()
    }
     func setupButton() {
        NSLayoutConstraint.activate([
            faButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -25),
            faButton.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -25),
            faButton.heightAnchor.constraint(equalToConstant: 65),
            faButton.widthAnchor.constraint(equalToConstant: 65)
            ])
        faButton.layer.cornerRadius = 35
        faButton.layer.masksToBounds = true
        faButton.layer.borderColor = UIColor.lightGray.cgColor
        faButton.layer.borderWidth = 3
    }
     lazy var faButton: UIButton = {
        let button = UIButton(frame: .zero)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.backgroundColor = #colorLiteral(red: 0.1411764771, green: 0.3960784376, blue: 0.5647059083, alpha: 1)
        button.tintColor = UIColor.white
        button.addTarget(self, action: #selector(fabTapped(_:)), for: .touchUpInside)
        let boldConfig = UIImage.SymbolConfiguration(weight: .bold)
        let boldSearch = UIImage(systemName: "tablecells.badge.ellipsis", withConfiguration: boldConfig)
        button.setImage(boldSearch, for: .normal)
        return button
    }()
     @objc func fabTapped(_ button: UIButton) {
        print("button tapped")
   
         timedatestr = DateFormatter.localizedString(from: NSDate() as Date , dateStyle: .medium, timeStyle: .short)
          
//         let fileURL = NSURL(fileURLWithPath: "file:///Users/MacAirNew/Library/Developer/CoreSimulator/Devices/F4671161-9E1B-4EDE-96F9-9A4743FC8C22/data/Containers/Data/Application/6B9951F4-F3EC-4CC2-8ADC-02E2A152B0D5/Documents/ilevelReportOct%208,%202022%20at%202:25%20PM.pdf")
//               let activityViewController = UIActivityViewController(activityItems: [fileURL], applicationActivities: nil)
//               self.present(activityViewController, animated: true, completion: nil)
          
         print("\n timedatestr",timedatestr)
         SKLoader.sharedInstance.show()
                   let pdfFilePath = collectionView.exportAsPdfFromTable(pdfName: "ilevelReport\(timedatestr)")

         print("\n pdfFilePath",pdfFilePath)
         var filepathstr:String = String(format:"file://%@",pdfFilePath)
 
         
         let fileURL1 = NSURL(fileURLWithPath: pdfFilePath)
         let activityViewController1 = UIActivityViewController(activityItems: [fileURL1], applicationActivities: nil)
         self.present(activityViewController1, animated: true, completion: nil)
         print("\n filepathstr",filepathstr)
          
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
        getGrpDetails(userID: receivedUserID,subUserId: subUserId, contrID: receivedGID, fromDate: fromdatestr, date: datestr)

     }
      @objc func fromdatepickerchanged(_ sender: Any) {
        dismiss(animated: true, completion: nil)
       print(datePicker.date)
       
        let dateFormatterGet = DateFormatter()
       dateFormatterGet.dateFormat = "MMM d, yyyy"

       let dateFormatterPrint = DateFormatter()
       dateFormatterPrint.dateFormat = "yyyy-MM-dd"
        fromdatestr = dateFormatterPrint.string(from: fromdatePicker.date)
       print("fromdatestr:",fromdatestr)
       getGrpDetails(userID: receivedUserID,subUserId: subUserId, contrID: receivedGID, fromDate: fromdatestr, date: datestr)
          datePicker.minimumDate = fromdatePicker.date
     }
     func setProgress(_ progress: Double) {
        self.gaugeView.progress = progress
      }
     override var preferredStatusBarStyle: UIStatusBarStyle {
        .lightContent
    }
     @objc func onBackButtonClicked(_ sender: Any)
    {
        self.navigationController?.popViewController(animated: true)
    }
     func getGrpDetails(userID: Int,subUserId: Int, contrID: String,fromDate: String, date: String)
    {
        self.results.removeAllObjects()
 
        self.collectionView.reloadData()
        SKLoader.sharedInstance.show()
        faButton.isUserInteractionEnabled = true
        print("subUserId",subUserId)
        ClientService.sharedInstance.makeAPICall(url: "user/\(userID)/subuser/\(subUserId)/controller/\(contrID)/report?fromDate=%27\(fromDate)%27&toDate=%27\(date)%27&type=sendrevmsg", params:nil, method: .GET, success:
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
                             flag = 0
                            let code = json["code"] as? Int
                            let cmsg = json["message"] as? String
                             if(code == 200)
                            {
                        let posts = json["data"] as! Array<Any>
                                 for i in 0..<posts.count
                             {
                                
                                  
                                let ctrlMsg = ((posts[i] as AnyObject).value(forKey: "ctrlMsg") as? String ?? "nil")
                                let result = ctrlMsg.split(separator: ":")
                                if(String(result[0]).contains("TNP"))
                                {
                                    self.results.add(ctrlMsg)
                                    if(i as! Int == 0 )
                                    {
                                    let trimmedString = String(result[7]).trimmingCharacters(in: .whitespacesAndNewlines)
                                    if(trimmedString.elementsEqual("1"))
                                    {
                                        lblUName.text = "O₂"
                                    }
                                    else if(trimmedString.elementsEqual("2"))
                                    {
                                        lblUName.text = "Ar"
                                    }
                                    else if(trimmedString.elementsEqual("3"))
                                    {
                                        lblUName.text = "CO₂"
                                    }
                                    else if(trimmedString.elementsEqual("4"))
                                    {
                                        lblUName.text = "N₂"
                                    }
                                    else if(trimmedString.elementsEqual("5"))
                                    {
                                        lblUName.text = "N₂O"
                                    }
                                    else
                                    {
                                        lblUName.text = "LNG"
                                    }
                                    }
                                    if(flag == 0)
                                    {
                                        flag = 1
                                        lblPercent.text = String(result[1]+"%")
                                        gaugeView.removeFromSuperview()
                                        DispatchQueue.main.async
                                        { [self] in
                                            gaugeView.frame = CGRect(x: 20, y: 10, width: containerView.frame.size.width-40, height: containerView.frame.size.height-40)
                                            
                                             containerView.addSubview(gaugeView)
                                            self.gaugeView.stops = [
                                             (0.0, UIColor(red: 202/255, green: 11/255, blue: 11/255, alpha: 1)),
                                             (0.30, UIColor(red: 255/255, green: 152/255, blue: 0/255, alpha: 1)),
                                             (0.60, UIColor(red: 6/255, green: 165/255, blue: 16/255, alpha: 1))
                                            ]
                                            
                                            var val = String()
                                            if(result[1] == "100")
                                            {
                                                 val = "1.0"
                                            }
                                            else
                                            {
                                                 val = String("0."+result[1])
                                            }
                                            self.setProgress(Double(val)!)
                                           
                                            containerView.bringSubviewToFront(lblPercent)
                                            containerView.bringSubviewToFront(lblUName)
                                            containerView.bringSubviewToFront(datePicker)
                                            containerView.bringSubviewToFront(fromdatePicker)
                                            containerView.bringSubviewToFront(from_lbl)
                                            containerView.bringSubviewToFront(to_lbl)
                                              datePicker.isHidden = false
                                            fromdatePicker.isHidden = false
                                        }
                                    }
                                    else
                                    {
                                        //other value
                                    }
                                 }
                                else{
                                    //other value
                                }
                            }
                            self.collectionView.reloadData()
                            SKLoader.sharedInstance.hide()
                        }
                        else
                        {
                                let alertcontrolserver = UIAlertController.init(title : "Warning", message : cmsg, preferredStyle: .alert)
                                let okbtn1 = UIAlertAction(title: "OK", style: .default, handler: nil)
                                alertcontrolserver.addAction(okbtn1)
                                self.present(alertcontrolserver, animated: true, completion: nil)
                            faButton.isUserInteractionEnabled = false
                            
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
   
 
}
// MARK: - Get Current Date
extension Date{
    static func getCurrentDate() -> String{
           let dateFormatter = DateFormatter()
           dateFormatter.dateFormat = "yyyy-MM-dd"
           return dateFormatter.string(from: Date())
       }
}
 // MARK: - UICollectionViewDataSource
extension GraphViewController: UICollectionViewDataSource {

    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return results.count
    }

    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return 9
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        // swiftlint:disable force_cast
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: contentCellIdentifier,
                                                      for: indexPath) as! ContentCollectionViewCell
        if indexPath.section == 0
        {
            if indexPath.row == 0 {
                cell.contentLabel.text = "Date"
            }
            else if indexPath.row == 1 {
                cell.contentLabel.text = "Time"
            }
            else if indexPath.row == 2 {
                cell.contentLabel.text = "PPS"
            }
            else if indexPath.row == 3 {
                cell.contentLabel.text = "Level"
            }
            else if indexPath.row == 4 {
                cell.contentLabel.text = "(%)"
            }
            else if indexPath.row == 5 {
                cell.contentLabel.text = "KL"
            }
            else if indexPath.row == 6 {
                cell.contentLabel.text = "C Meter"
            }
            else if indexPath.row == 7 {
                cell.contentLabel.text = "Tons"
            }
            else if indexPath.row == 8 {
                cell.contentLabel.text = "B Volt"
            }
            else {
                cell.contentLabel.text = "S Volt"
            }
            
            cell.contentLabel.textColor = .white
            cell.contentView.backgroundColor = #colorLiteral(red: 0.1882352941, green: 0.6901960784, blue: 0.7803921569, alpha: 1)
            cell.contentLabel.font = UIFont(name: "AmericanTypewriter-Bold", size: 13.0)
        }
        else
        {
            let value = results[indexPath.section] as! String
            let result = value.split(separator: ":")
            
             if indexPath.row == 0
            {
                 cell.contentLabel.text = " \(result[21]) "
                 cell.contentLabel.font = UIFont(name: "AmericanTypewriter", size: 11.0)
            }
            else if indexPath.row == 1
            {
                let dateFormatterGet = DateFormatter()
                dateFormatterGet.dateFormat = "HH;mm;ss"

                let dateFormatterPrint = DateFormatter()
                dateFormatterPrint.dateFormat = "h:mm a"

                let date: Date? = dateFormatterGet.date(from:String(result[23]))
                cell.contentLabel.text = dateFormatterPrint.string(from: date!)
            }
            else if indexPath.row == 2
            {
                cell.contentLabel.text = String(result[5])
            }
            else if indexPath.row == 3
            {
                cell.contentLabel.text = String(result[3])
            }
            else if indexPath.row == 4
            {
                cell.contentLabel.text = String(result[1])
            }
            else if indexPath.row == 5
            {
                let klval = (result[9] as NSString).floatValue
                cell.contentLabel.text = String(klval/1000)
            }
            else if indexPath.row == 6
            {
                cell.contentLabel.text = String(result[13])
            }
            else if indexPath.row == 7
            {
                cell.contentLabel.text = String(result[11])
            }
            else if indexPath.row == 8
            {
                cell.contentLabel.text = String(result[15])
            }
            else
            {
                cell.contentLabel.text = String(result[17])
            }
            
            if indexPath.section % 2 != 0 {
                cell.backgroundColor = UIColor(white: 242/255.0, alpha: 1.0)
            } else {
                cell.backgroundColor = UIColor.white
            }
        }

        return cell
    }
    
 
}

// MARK: - UICollectionViewDelegate
extension GraphViewController: UICollectionViewDelegate {

}
extension UICollectionView {
    func exportAsPdfFromTable(pdfName:String) -> String {
         let originalBounds = self.bounds
        self.bounds = CGRect(x:originalBounds.origin.x, y: originalBounds.origin.y, width: self.contentSize.width, height: self.contentSize.height)
        let pdfPageFrame = CGRect(x: 0, y: 0, width: self.bounds.size.width, height: self.contentSize.height)

        let pdfData = NSMutableData()
        UIGraphicsBeginPDFContextToData(pdfData, pdfPageFrame, nil)
        UIGraphicsBeginPDFPageWithInfo(pdfPageFrame, nil)
        guard let pdfContext = UIGraphicsGetCurrentContext() else { return "" }
        self.layer.render(in: pdfContext)
        UIGraphicsEndPDFContext()
        self.bounds = originalBounds
        // Save pdf data
        return self.saveTablePdf(data: pdfData,name:pdfName)
        
       // print(documentsFileName)

    }
    func saveTablePdf(data: NSMutableData,name:String) -> String {

        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        let docDirectoryPath = paths[0]
        let pdfPath = docDirectoryPath.appendingPathComponent("\(name).pdf")
        if data.write(to: pdfPath, atomically: true) {
            //path = pdfPath.path
            print("saveTablePdf",pdfPath.path)
             return pdfPath.path
            
              SKLoader.sharedInstance.hide()
        } else {
            return ""
        }
        
      
        
    }

}


