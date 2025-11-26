//
//  PdfViewController.swift
//  iLevel
//
//  Created by mac Air New on 9/9/22.
//

import UIKit
import PDFKit

class PdfViewController: UIViewController {

    var pdfview = PDFView()
    var pdfurl:URL!
    var pdfurlstr:String!
    var pdfData = Data()
    var back_btn = UIButton()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        back_btn.frame = CGRect(x: 20, y: 50, width: 100, height: 30)
        back_btn.setTitle("<-back", for: .normal)
        back_btn.setTitleColor(.black, for: .normal)
        back_btn.addTarget(self, action: #selector(backaction(sender:)), for: .touchUpInside)
        self.view.addSubview(back_btn)
        
        self.view.addSubview(pdfview)
        
        print("pdfurlstr",pdfurlstr)
        
        
          let pdfURL1 =  URL(fileURLWithPath: pdfurlstr)
 
 
        if let document =  PDFDocument(url: pdfURL1 as URL)
            //PDFDocument(url: URL(string: pdfurlstr) ?? pdfurl)
        {
            pdfview.document = document
        }
//        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0, execute: {
//            self.navigationController?.popViewController(animated: true)
//        })
      }
    
    @objc func backaction(sender: UIButton)
    {
        self.navigationController?.popViewController(animated: true)
    }

}
