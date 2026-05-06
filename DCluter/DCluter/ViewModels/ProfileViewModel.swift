// Project: RodriguezMartin-ProjectPart2
// EID: mgr2696
// Course: CS329E

import Foundation
import FirebaseAuth
import FirebaseFirestore
import UIKit

struct UserProfile {
    var name: String
    var email: String
    var phone: String
    var instagram: String
    var profileImageURL: String

    init(name: String = "", email: String = "", phone: String = "",
         instagram: String = "", profileImageURL: String = "") {
        self.name = name
        self.email = email
        self.phone = phone
        self.instagram = instagram
        self.profileImageURL = profileImageURL
    }

    init?(data: [String: Any]) {
        self.name = data["name"] as? String ?? ""
        self.email = data["email"] as? String ?? ""
        self.phone = data["phone"] as? String ?? ""
        self.instagram = data["instagram"] as? String ?? ""
        self.profileImageURL = data["profileImageURL"] as? String ?? ""
    }

    var dictionary: [String: Any] {
        [
            "name": name,
            "email": email,
            "phone": phone,
            "instagram": instagram,
            "profileImageURL": profileImageURL
        ]
    }
}

class ProfileViewModel: ObservableObject {
    @Published var profile = UserProfile()
    @Published var isLoading = false
    @Published var isSaving = false
    @Published var savedSuccessfully = false
    @Published var errorMessage = ""

    private let db = Firestore.firestore()

    private var uid: String? {
        Auth.auth().currentUser?.uid
    }

    // MARK: - Load

    func loadProfile() {
        guard let uid = uid else { return }
        isLoading = true

        db.collection("users").document(uid).getDocument { [weak self] snapshot, error in
            DispatchQueue.main.async {
                self?.isLoading = false
                if let data = snapshot?.data(), let profile = UserProfile(data: data) {
                    self?.profile = profile
                } else if let error = error {
                    self?.errorMessage = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Save

    func saveProfile() {
        guard let uid = uid else { return }
        isSaving = true
        errorMessage = ""

        db.collection("users").document(uid).setData(profile.dictionary, merge: true) { [weak self] error in
            DispatchQueue.main.async {
                self?.isSaving = false
                if let error = error {
                    self?.errorMessage = error.localizedDescription
                } else {
                    self?.savedSuccessfully = true
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self?.savedSuccessfully = false
                    }
                }
            }
        }
    }

    // MARK: - Create initial profile on registration

    func createInitialProfile(uid: String, email: String) {
        let profile = UserProfile(email: email)
        db.collection("users").document(uid).setData(profile.dictionary)
    }

    // MARK: - Profile Image (persisted locally in Documents directory)
    // Saved as profile_<uid>.jpg so it survives log out / log in on the same device.

    func saveProfileImage(_ image: UIImage) {
        guard let uid = uid,
              let data = image.jpegData(compressionQuality: 0.75) else { return }
        let url = localImageURL(for: uid)
        try? data.write(to: url, options: .atomic)
    }

    func loadProfileImage() -> UIImage? {
        guard let uid = uid else { return nil }
        let url = localImageURL(for: uid)
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    private func localImageURL(for uid: String) -> URL {
        FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("profile_\(uid).jpg")
    }
}
