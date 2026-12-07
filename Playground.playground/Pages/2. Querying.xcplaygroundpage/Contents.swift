import Foundation
import OpenFIGI

import PlaygroundSupport
let page = PlaygroundPage.current
page.needsIndefiniteExecution = true


Task{
	
	do {
		
		let requests: [QueryTask] = [
			QueryTask(query: "AAPL", exchange: Exchange.mic("XNGS"))
		]
		
		let figiProvider = OpenFIGI.Service
			.search(tasks: requests)
			.perform()

		let data = try JSONEncoder().encode(requests)
		let obj = try JSONSerialization.jsonObject(with: data)
		print(obj)
		
		for try await response in figiProvider{
			print(response.request)
			switch response.result{
			case .failure(let error):
				print("ERROR:",error)
			case .success(let matches):
				print("RESPONSE:")
				matches.forEach{print($0)}
			}
			print(String(repeating: "-", count: 60))
		}

	} catch OpenFIGIError.httpError(let code, let body) {
		print("HTTP \(code):", String(data: body, encoding: .utf8) ?? "")
	} catch OpenFIGIError.decodingFailed(let err) {
		print("Decoding failed:", err)
	} catch{
		print("unexpected error", error)
	}
}
