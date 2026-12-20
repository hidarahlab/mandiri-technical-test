//
//  GenreTableViewCell.swift
//  mandiri-technical-test
//
//  Created by Rahmad Hidayat on 20/12/26.
//

import UIKit

class GenreTableViewCell: UITableViewCell {

    @IBOutlet private weak var labelName: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        
    }
    
    func configure(with genre: Genre) {
        labelName.text = genre.name
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}
