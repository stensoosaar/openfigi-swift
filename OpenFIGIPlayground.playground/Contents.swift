import Foundation
import OpenFIGI

import PlaygroundSupport
let page = PlaygroundPage.current
page.needsIndefiniteExecution = true



let requests: [Request] = [
	Request(id: Identity("US0378331005", type: .ISIN,)),
]

Task{
	do {

		let responses = try await OpenFIGI.Service
			.mapping(tasks: requests)
			.perform()
		
		responses.forEach { array in
			array.data.forEach({print($0)})
		}

	} catch OpenFIGIError.httpError(let code, let body) {
		print("HTTP \(code):", String(data: body, encoding: .utf8) ?? "")
	} catch OpenFIGIError.decodingFailed(let err) {
		print("Decode failed:", err)
	} catch OpenFIGIError.requestFailed(let err) {
		print("Network error:", err.localizedDescription)
	}
}
