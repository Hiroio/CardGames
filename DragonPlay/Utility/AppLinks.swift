//
//  AppLinks.swift
//  DragonPlay
//

import Foundation

enum AppLinks {
  static let privacyPolicyURLString = "https://nexvarlume.store/dragonplay-policy"
  static let termsOfServiceURLString = "https://nexvarlume.store/dragonplay-terms"
  static let supportEmail = "yordansimeonov61@icloud.com"

  static var privacyPolicy: URL {
    URL(string: privacyPolicyURLString)!
  }

  static var termsOfService: URL {
    URL(string: termsOfServiceURLString)!
  }

  static var supportMailto: URL {
    URL(string: "mailto:\(supportEmail)")!
  }
}
