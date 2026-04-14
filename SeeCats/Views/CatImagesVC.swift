//
//  CatImagesVC.swift
//  SeeCats
//
//  Created by Soren Inis Ngo on 13/04/2026.
//

import UIKit
import Toaster
import KRProgressHUD
import PhotosUI

class CatImagesVC: UITableViewController {
  private var _catImages: [SCImage] = []
  
  override func viewDidLoad() {
    super.viewDidLoad()
    _setupViews()
    
    
//    Task {
//      do {
//        let scImage = try await SCImage.find(withId: "Hb2N6tYTJ") as! SCImage
//        print("scImage.id:", scImage.id)
//        print("scImage.url:", scImage.url)
//        print("tim thanh cong")
//      } catch {
//        print("error:", error.localizedDescription)
//      }
//
//    }
    
    
    
    
    _refreshCatImagesData() // ##################
  }
  
  private func _setupViews() {
  }
  
  private func _refreshCatImagesData() {
    Task {
      KRProgressHUD.show()
      do {
        var params = SCImage.SearchParams()
        params.size = .med
        params.mime_types = .jpg
        params.format = .json
        params.has_breeds = true
        params.order = .DESC
        params.page = 0
        params.limit = 25
        params.include_breeds = 1
        params.include_categories = 1
        
        _catImages = try await SCImage.search(WithParams: params)
        tableView.reloadData()
      } catch {
        _ = Toast(text: error.localizedDescription).show()
      }
      KRProgressHUD.dismiss()
    }
  }
  
  @IBAction func addButtonTapped(_ sender: UIBarButtonItem) {
    _presentPicker()
  }
  
  private func _presentPicker() {
    var config = PHPickerConfiguration()
    config.filter = .images
    config.selectionLimit = 1
    
    let picker = PHPickerViewController(configuration: config)
    picker.delegate = self
    self.present(picker, animated: true)
  }
}

extension CatImagesVC {
  override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
    return _catImages.count
  }
  
  override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
    let cell = tableView.dequeueReusableCell(withIdentifier: ReuseID.CatImageCell.rawValue) as! CatImageCell
    
    let data = _catImages[indexPath.row]
    cell.updateCell(withData: data)
    
    return cell
  }
  
  override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
    let rowWidth = tableView.frame.width - (8 * 2)
    let imageWidth = CGFloat(_catImages[indexPath.row].width!)
    let imageHeight = CGFloat(_catImages[indexPath.row].height!)
    
    let rowHeight = (imageHeight / imageWidth) * rowWidth + 8
    
    return rowHeight
  }
  
  override func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
    return .delete
  }
  
  override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
    if editingStyle == .delete {
      let id = _catImages[indexPath.row].id!
      
      Task {
        KRProgressHUD.show()
        do {
          try await SCImage.delete(withId: id)
          tableView.beginUpdates()
          
          _catImages.remove(at: indexPath.row)
          tableView.deleteRows(at: [indexPath], with: .fade)
          
          tableView.endUpdates()
        } catch {
          _ = Toast(text: error.localizedDescription).show()
        }
        KRProgressHUD.dismiss()
      }
    }
  }
}

extension CatImagesVC: PHPickerViewControllerDelegate {
  func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
    picker.dismiss(animated: true)
    
    guard let provider = results.first?.itemProvider, provider.canLoadObject(ofClass: UIImage.self) else { return }
    
    provider.loadObject(ofClass: UIImage.self) { [weak self] image, error in
      if let selectedImage = image as? UIImage {
        let imageData = selectedImage.jpegData(compressionQuality: 1)!
        Task {
          KRProgressHUD.show()
          do {
            let newCatImage = try await SCImage.upload(withData: imageData)
            self?._catImages.append(newCatImage)
            self?.tableView.reloadData()
          } catch {
            _ = Toast(text: error.localizedDescription).show()
          }
          KRProgressHUD.dismiss()
        }
      }
    }
  }
}
