# NtorqKast — iOS app project (prototype)

Suraj, ye pura iPhone app ka code hai. Isse IPA banega, lekin IPA banane ke liye
**Mac + Xcode** chahiye. iPhone par akele IPA nahi banta, aur bina Apple signing
ke koi IPA install bhi nahi hota — ye Apple ka rule hai, mera nahi.

## Mac hai (tumhara ya dost ka) toh

1. Mac par App Store se **Xcode** install karo (free hai).
2. Xcode kholo → **Create New Project** → iOS → **App** → naam `NtorqKast`,
   Interface: SwiftUI, Language: Swift.
3. Project mein jo `ContentView.swift` bane, uska pura code hata ke is folder
   wali `NtorqKast/ContentView.swift` ka code paste karo.
   `NtorqKastApp.swift` ke saath bhi waisa hi karo.
4. Project settings → **Signing & Capabilities** → apni Apple ID se
   "Personal Team" select karo. Free Apple ID se app tumhare iPhone par
   **7 din** chalegi, phir dobara install karna padega.
   Apple Developer account ($99/year) ho toh 1 saal chalegi / TestFlight bhi hoga.
5. Info tab mein ye do permission lines add karo (warna app crash hogi):
   - `Privacy - Bluetooth Always Usage Description` → "Scooter dhundhne ke liye"
   - `Privacy - Location When In Use Usage Description` → "Ride speed ke liye"
6. iPhone cable se jodo, upar apna iPhone select karo, **Run (▶)** dabao.
   App seedha tumhare phone par install ho jayegi. IPA file chahiye toh
   Product → Archive → Distribute App se banti hai, lekin wo bhi signing ke
   bina dusre phone par nahi chalegi.

## Mac nahi hai toh

- Kisi dost ke Mac par 15 minute lagega, upar wale steps se.
- Ya phir web prototype jo maine chat mein bheja hai, wahi home screen par
  shortcut bana ke use karo — bina Mac ke wahi sabse aasan hai.

## App mein kya hai

- Dashboard: speedometer, Rain/Street/Race mode, navigation card, music card
- Demo speed slider + GPS se asli speed
- Connect tab: Bluetooth scan — scooter on karke dekho, TVS/Ntorq naam
  dikhta hai kya. Dikh jaye toh screenshot bhej dena, aage ka kaam wahi se hoga.

## Sach baat

Ye app abhi scooter ke dashboard par screen mirror **nahi** karta.
Uske liye TVS SmartXonnect ka protocol chahiye jo public nahi hai.
KlustrKast bhi Ntorq 150 ko support nahi karta (sirf RTX 300 / RTR 4V Top).
