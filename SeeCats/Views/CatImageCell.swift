//
//  CatImageCell.swift
//  SeeCats
//
//  Created by Soren Inis Ngo on 13/04/2026.
//

import UIKit
import AlamofireImage

class CatImageCell: UITableViewCell {
  @IBOutlet weak var _imgImage: UIImageView!
  
  func updateCell(withData data: SCImage) {
    _imgImage.layer.cornerRadius = 8
    _imgImage.image = nil
    _imgImage.af.setImage(withURL: URL(string: data.url!)!)
  }
}
