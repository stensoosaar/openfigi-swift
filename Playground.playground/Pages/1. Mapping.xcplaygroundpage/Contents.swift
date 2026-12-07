import OpenFIGI
import Foundation

import PlaygroundSupport
let page = PlaygroundPage.current
page.needsIndefiniteExecution = true

let requests: [MappingTask] = [
	MappingTask(id: Identity("US0378331005", type: .ISIN,)),
	MappingTask(id: Identity("ES", type: .EXCH_SYMBOL), exchange: Exchange.mic("XCME"), securityType2: "Future"),
	MappingTask(id: Identity("MESZ6", type: .FULL_EXCHANGE_SYMBOL), exchange: Exchange.mic("XCME"), securityType2: "Future")
]


Task{

	let figiProvider = OpenFIGI.Service
		.mapping(tasks: requests)
		.perform()
	
	do {
	
		let data = try JSONEncoder().encode(requests)
		let obj = try JSONSerialization.jsonObject(with: data)
		
		for try await response in figiProvider{
			print(response.request)
			print(String(repeating: "-", count: 60))
			switch response.result{
			case .failure(let error):
				print(error)
			case .success(let matches):
				matches.forEach{print($0)}
			}
			print("\n")
		}

	} catch OpenFIGIError.httpError(let code, let body) {
		print("HTTP \(code):", String(data: body, encoding: .utf8) ?? "")
	} catch OpenFIGIError.decodingFailed(let err) {
		print("Decoding failed:", err)
	} catch{
		print("Unexpected error", error)
	}
	
}
