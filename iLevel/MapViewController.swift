//
//  MapViewController.swift
//  iLevel
//
//  Created by mac Air New on 5/5/22.
//

import UIKit
import MapKit
import CoreLocation
import CocoaMQTT


class MapViewController: UIViewController {
    
    @IBOutlet weak var mapView: MKMapView!
    var locationManager: CLLocationManager!
    var flt_lat : Float64?
    var flt_long : Float64?
    var latlongcheck = false
    @IBOutlet weak var mapTypeSegmentedControl: UISegmentedControl!

    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.mapView.delegate = self
        //mapView.showsUserLocation = true
        mapView.mapType = MKMapType.hybridFlyover
        
        locationManager = CLLocationManager()
        locationManager.requestWhenInUseAuthorization()
        locationManager.delegate = self
        
        NotificationCenter.default.addObserver(self, selector: #selector(publishForGetLatLong), name: Notification.Name("mqttConnected"), object: nil)
        
        NotificationCenter.default.addObserver(self, selector: #selector(changeMapPin), name: Notification.Name("LocationUpdate"), object: nil)
         UserDefaults.standard.set("Location", forKey: "MqttTopic")
        mapTypeSegmentedControl.selectedSegmentIndex = 0
        mapView.bringSubviewToFront(mapTypeSegmentedControl)
        SKLoader.sharedInstance.show()
    }
    @IBAction func mapTypeChanged(_ sender: UISegmentedControl) {
          switch sender.selectedSegmentIndex {
          case 0:
              mapView.mapType = .standard
          case 1:
              mapView.mapType = .satellite
          case 2:
              mapView.mapType = .hybrid
          default:
              break
          }
      }
    
    // MARK: viewWillAppear -----------------------------------------------------------
    override func viewWillAppear(_ animated: Bool)
    {
        super.viewWillAppear(animated)
        MQTTServer.sharedInstanceMqtt.mqttSetting()
        MQTTServer.sharedInstanceMqtt.mqttConnect()
                                DispatchQueue.main.asyncAfter(deadline: .now() + 20.0)
                                {
                                    if(self.latlongcheck == false)
                                    {
                                        print("Can't get your Devic")
                                        self.showToast(message: "Can't get your Device location because This is not a GPRS Unit" , seconds: 5.0)
                                    }
                                }
        
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        NotificationCenter.default.removeObserver(self)
       // MQTTServer.sharedInstanceMqtt.disconnect()
    }
    
    @objc func publishForGetLatLong(notification: NSNotification)
    {
        let DeviceId = UserDefaults.standard.value(forKey: "DeviceId") as! String
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0)
        {
            
            let params = ["sentSms": "#latlong"] as Dictionary<String, Any>
          let jsonData = try! JSONSerialization.data(withJSONObject: params, options: [])
          let jsonString = NSString(data: jsonData, encoding: String.Encoding.utf8.rawValue)! as String
 
            //MQTTServer.sharedInstanceMqtt.mqtt!.publish("tweet-response/\(DeviceId)", withString: "{“sentSms”:”#latlong”}", qos: .qos1, DUP: false, retained: false, properties: publishProperties)
            print("publishForGetLatLong get-tweet-response/\(DeviceId)")
             MQTTServer.sharedInstanceMqtt.mqtt!.publish("get-tweet-response/\(DeviceId)", withString: jsonString, qos: .qos1)

        }
   
    }
    
    @objc func changeMapPin(notification: NSNotification)
    {
        print(notification.object ?? "") //myObject
        //print(notification.userInfo ?? "") //[AnyHashable("key"): "Value"]
        
        let notObj = notification.object as! String
        if let data = notObj.data(using: .utf8)
        {
            do {
                let json = try JSONSerialization.jsonObject(with: data, options: .mutableContainers) as? [String:AnyObject]
                print(json as Any)
                let locDetails = json?["cM"]
                let result = (locDetails as! String).split(separator: ":")
               
                if (result.count<10)
                {
                    let cDate = json?["cD"]
                    let cTime = json?["cT"]
                    
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "dd/MM/yyyy HH:mm:ss"
                    
                    let dateFormatterPrint = DateFormatter()
                    dateFormatterPrint.dateFormat = "MMM d, yyyy - h:mm a"
                    
                    let date: Date? = dateFormatter.date(from: ""+(cDate as! String)+" "+(cTime as! String))
                    
                    let str_lat = String(result[2])
                    let str_long = String(result[4])
                    if(str_lat != "0.000000" && str_long != "0.000000")
                    {
                        latlongcheck = true
                        let trimmedStringLat = str_lat.trimmingCharacters(in: .whitespacesAndNewlines)
                        let trimmedStringLong = str_long.trimmingCharacters(in: .whitespacesAndNewlines)
                        
                        let floatValLat  = (trimmedStringLat as NSString).floatValue
                        let floatValLong  = (trimmedStringLong as NSString).floatValue
                        
                        self.setPinInMap(title: "\(UserDefaults.standard.value(forKey: "UnitName") as? String ?? "")", subtitle: dateFormatterPrint.string(from: date!), lat: floatValLat, long: floatValLong)
                        
                        SKLoader.sharedInstance.hide()
                }
                    else
                    {
                        //                        DispatchQueue.main.asyncAfter(deadline: .now() + 60.0)
                        //                        {
                                                    print("Can't get your Devic")
                                                    self.showToast(message: "Can't get your Device location because This is not a GPRS Unit" , seconds: 2.0)

                        //                        }
                    }
                }
                else
                {
                    //taker details
                }
                
            } catch {
                print("Something went wrong")
            }
        }
    }
    
    
    func setPinInMap(title:String, subtitle:String, lat:Float, long:Float)
    {
        let location = CLLocationCoordinate2DMake(CLLocationDegrees(lat), CLLocationDegrees(long))
        //let span = MKCoordinateSpan(latitudeDelta: 13.0, longitudeDelta: 13.0)
        //let region =  MKCoordinateRegion(center: location, span: span)
        
        mapView.setRegion(MKCoordinateRegion(center: location, latitudinalMeters: 5000, longitudinalMeters: 5000), animated: true)
        //mapView.setRegion(region, animated: true)
        let annonation = MKPointAnnotation()
        annonation.coordinate = location
        annonation.title = ""
        annonation.subtitle = ""
        mapView.addAnnotation(annonation)
    }

}

extension MapViewController: MKMapViewDelegate {
    
    func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView?
    {
        if (annotation is MKUserLocation)
        {
            return nil
        }

        /*let annotationidentifier = "Annotationidentifier"

        var annotationview:MKAnnotationView
        annotationview = MKAnnotationView(annotation: annotation, reuseIdentifier: annotationidentifier)

       /* let btn = UIButton(type: .detailDisclosure)
        btn.addTarget(self, action: #selector(MapViewController.hirenagravat(sender:)), for: .touchUpInside)

        annotationview.rightCalloutAccessoryView = btn
        annotationview.image = UIImage(named: "images (4).jpeg")*/

        annotationview.canShowCallout = true

        return annotationview*/
        
        /*let reuseId = "Annotationidentifier"
        var anView = mapView.dequeueReusableAnnotationView(withIdentifier: reuseId)
        if anView == nil {
            anView = MKAnnotationView(annotation: annotation, reuseIdentifier: reuseId)
            anView!.image = UIImage(systemName: "mappin")
            anView!.canShowCallout = true
        }
        else {
            //we are re-using a view, update its annotation reference...
            anView!.annotation = annotation
        }
        
        return anView*/
        
        let pin = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: nil)
        pin.canShowCallout = true

        let button = UIButton(type: .detailDisclosure)
        pin.rightCalloutAccessoryView = button

        if annotation.isEqual(mapView.userLocation) {
            return nil
        }
        return pin
                
    }
}

extension MapViewController: CLLocationManagerDelegate {
    
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation])
    {
        let locValue:CLLocationCoordinate2D = manager.location!.coordinate
        print("locations = \(locValue.latitude) \(locValue.longitude)")

        locationManager.stopUpdatingLocation()
    }
}

extension CLLocation {
    var dms: String { latitude + " " + longitude }
    var latitude: String {
        let (degrees, minutes, seconds) = coordinate.latitude.dms
        return String(format: "%d°%d'%d\"%@", abs(degrees), minutes, seconds, degrees >= 0 ? "N" : "S")
    }
    var longitude: String {
        let (degrees, minutes, seconds) = coordinate.longitude.dms
        return String(format: "%d°%d'%d\"%@", abs(degrees), minutes, seconds, degrees >= 0 ? "E" : "W")
    }
}

extension BinaryFloatingPoint {
    var dms: (degrees: Int, minutes: Int, seconds: Int) {
        var seconds = Int(self * 3600)
        let degrees = seconds / 3600
        seconds = abs(seconds % 3600)
        return (degrees, seconds / 60, seconds % 60)
    }
}


