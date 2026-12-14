extends RefCounted
class_name KodeRedeem









const KODE := {
	"SIGMAREMAKE": {"emas": 1000, "berlian": 100, "ket": "Hadiah selamat datang"},
	"BATTLEINSTYLE": {"emas": 500, "token": 50, "ket": "Sigma! Battle in Style!"},
	"VIVA2026": {"berlian": 200, "sampai": "2026-12-31", "ket": "Hadiah akhir tahun"},
	"CYBERPHANTOM": {"pakaian": "Aegis", "ket": "Hero AEGIS"},
	"LSOWNER11111111": {"pemilik": true, "ket": "Akun pemilik Limited Studio"},
	"LIMITEDGG": {"jadi": 99999, "ket": "Emas, Token & Berlian jadi 99999"},
}



static func tukar(masukan: String) -> Dictionary:
	var d := SesiSigma.d
	var kode := masukan.strip_edges().to_upper().replace(" ", "").replace("-", "")
	if kode == "":
		return {"ok": false, "pesan": "Invalid input. Redemption failed.", "hadiah": []}
	if not KODE.has(kode):
		return {"ok": false, "pesan": "Invalid codeword. Redemption failed.", "hadiah": []}
	if not (d.get("kode_dipakai") is Array):
		d.kode_dipakai = []
	if (d.kode_dipakai as Array).has(kode):
		return {"ok": false, "pesan": "Already redeemed codeword", "hadiah": []}
	var isi: Dictionary = KODE[kode]
	var sampai := str(isi.get("sampai", ""))
	if sampai != "" and Time.get_date_string_from_system() > sampai:
		return {"ok": false, "pesan": "This codeword has expired. Redemption failed.", "hadiah": []}
	var hadiah := []
	if bool(isi.get("pemilik", false)):
		d.pemilik = true
		hadiah.append(["SG_Icon_Celebrity", "Akun pemilik Limited Studio"])
	if int(isi.get("jadi", 0)) > 0:
		var n := int(isi.jadi)
		d.emas = maxi(int(d.emas), n)
		d.token = maxi(int(d.get("token", 0)), n)
		d.berlian = maxi(int(d.berlian), n)
		hadiah.append(["SG_UI_Icon_Gold", "%d Emas" % n])
		hadiah.append(["SG_Icon_token", "%d Token" % n])
		hadiah.append(["SG_UI_Icon_bigdiamond", "%d Berlian" % n])
	if int(isi.get("emas", 0)) > 0:
		d.emas = int(d.emas) + int(isi.emas)
		hadiah.append(["SG_UI_Icon_Gold", "%d Emas" % int(isi.emas)])
	if int(isi.get("token", 0)) > 0:
		d.token = int(d.get("token", 0)) + int(isi.token)
		hadiah.append(["SG_Icon_token", "%d Token" % int(isi.token)])
	if int(isi.get("berlian", 0)) > 0:
		d.berlian = int(d.berlian) + int(isi.berlian)
		hadiah.append(["SG_UI_Icon_bigdiamond", "%d Berlian" % int(isi.berlian)])
	var baju := str(isi.get("pakaian", ""))
	if baju != "":
		if (d.milik as Array).has(baju):
			d.emas = int(d.emas) + 1000
			hadiah.append(["SG_UI_Icon_Gold", "1000 Emas (pengganti %s)" % baju])
		else:
			d.milik.append(baju)
			hadiah.append(["SG_Icon_avatar_" + baju, "Set " + baju])
	d.kode_dipakai.append(kode)
	SesiSigma.simpan()
	return {"ok": true, "pesan": "Redemption successful!  " + str(isi.get("ket", "")), "hadiah": hadiah}
