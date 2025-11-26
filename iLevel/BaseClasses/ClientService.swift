//
//  ClientService.swift
//  iLevel
//
//  Created by mac Air New on 4/18/22.
//

import UIKit
import Foundation

//HTTP Methods
enum HttpMethod : String {
   case  GET
   case  POST
   case  DELETE
   case  PUT
}

class ClientService: NSObject {
    
    static let sharedInstance = ClientService()
     var request : URLRequest?
     var session : URLSession?

    public func makeAPICall(url: String,params: Dictionary<String, Any>?, method: HttpMethod, success:@escaping ( Data? ,HTTPURLResponse?  , NSError? ) -> Void, failure: @escaping ( Data? ,HTTPURLResponse?  , NSError? )-> Void)
    {
        let baseURl = "http://3.1.62.165:8080/api/v1/"
        request = URLRequest(url: URL(string: baseURl+url)!)

        print("URL = \(baseURl+url)")

        if let params = params {

            let  jsonData = try? JSONSerialization.data(withJSONObject: params, options: .prettyPrinted)

            request?.setValue("application/json", forHTTPHeaderField: "Content-Type")
            request?.httpBody = jsonData//?.base64EncodedData()
            //paramString.data(using: String.Encoding.utf8)
            
            /*if let JSONString = String(data: jsonData!, encoding: String.Encoding.utf8) {
               print(JSONString)
            }*/
        }
        
        request?.httpMethod = method.rawValue

        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = 30
        configuration.timeoutIntervalForResource = 30

        session = URLSession(configuration: configuration)
        //session?.configuration.timeoutIntervalForResource = 5
        //session?.configuration.timeoutIntervalForRequest = 5

        session?.dataTask(with: request! as URLRequest) { (data, response, error) -> Void in
            if let data = data {

                if let response = response as? HTTPURLResponse, 200...299 ~= response.statusCode {
                    success(data , response , error as? NSError)
                } else {
                    failure(data , response as? HTTPURLResponse, error as? NSError)
                }
            }else {
                failure(data , response as? HTTPURLResponse, error as? NSError)
            }
            }.resume()
      }

}
